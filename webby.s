.intel_syntax noprefix
.global _start
_start:

socket:
mov rdi, 2
mov rsi, 1
mov rdx, 0
mov rax, 41
syscall
mov r8, rax

binding:
mov rbp, rsp
sub rsp, 16
mov WORD PTR [rsp],2
mov WORD PTR [rsp+2],0x5000
mov WORD PTR [rsp+4],0

mov rdi, r8
mov rsi, rsp
mov rdx, 16
mov rax, 49
syscall
mov rsp,rbp

listen:
mov rdi,r8
mov rsi,0
mov rax, 50
syscall

accept:
xor rdx, rdx
xor rsi, rsi
mov rdi, r8
mov rax, 43
syscall
mov r9, rax

fork:
mov rax,57
syscall
cmp rax, 0
je child_process

closing_parent_fd:
mov rdi, r9
mov rax, 3
syscall
jmp accept

child_process:
mov rdi,r8
mov rax,3
syscall

mov rbp, rsp
sub rsp, 512

mov rdi, r9
mov rsi, rsp
mov rdx, 512
mov rax, 0
syscall
mov r10,rax
mov rbx,rsp

Get_or_Post:
cmp BYTE PTR [rbx], 'P'
je Post

Get:
mov r11,rbx
add r11, 3
mov r12,r11


Gloop:
add r11, 1
cmp BYTE PTR [r11],0x20
jne Gloop
mov BYTE PTR [r11],0

Gopen_file:
add r12,1
mov rdi, r12
mov rsi,0
mov rax, 2
syscall
mov r10,rax

Gread_file:
mov rdi, r10
mov rsi, rbx
mov rdx,512
mov rax, 0
syscall
mov r12, rax

Gclose_file:
mov rdi,r10
mov rax, 3
syscall

Gsend_ok_toclient:
mov rdi,r9
lea rsi, [rip+path]
mov rdx,19
mov rax, 1
syscall

Gsend_data_toclient:
mov rdx,r12
mov rdi, r9
mov rsi, rbx
mov rax, 1
syscall
jmp exit

Post:
xor r11,r11
xor r12,r12
mov r11,rbx
add r11,4
mov r12, r11

Ploop:
add r11, 1
cmp BYTE PTR [r11],0x20
jne Ploop
mov BYTE PTR [r11],0

Popen_or_create_file:
add r12,1
mov rdi, r12
mov rsi, 577
mov rdx,0777
mov rax, 2
syscall
mov r11,rax
mov r12,rbx
mov r13,0

checking:
cmp BYTE PTR [r12], 0x0D
jne move
inc r12
inc r13
cmp BYTE PTR [r12],0x0A
jne move
inc r12
inc r13
cmp BYTE PTR [r12],0x0D
jne move
inc r12
inc r13
cmp BYTE PTR [r12],0x0A
jne move
inc r12
inc r13
jmp calcul_content_lenght

move:
inc r12
inc r13
jmp checking

calcul_content_lenght:
sub r10,r13

Pwrite_file:
mov rdi, r11
mov rsi, r12
mov rdx, r10
mov rax ,1
syscall

Pclose_file:
mov rdi, r11
mov rax, 3
syscall

Psend_ok_toclient:
mov rdi, r9
lea rsi,[rip+path]
mov rdx, 19
mov rax, 1
syscall

exit:
mov rsp, rbp
mov rdi,r9
mov rax, 3
syscall

mov rdi, 40
mov rax, 60
syscall

path:
.asciz "HTTP/1.0 200 OK\r\n\r\n"

