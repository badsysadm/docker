.text
.global __syscall4
.global __syscall5
.global __syscall6
__syscall4:
    mov %r8, %r10
    jmp enter_kernel
__syscall5:
    mov %r8, %r10
    mov %r9, %r8
    jmp enter_kernel
__syscall6:
    mov %r8, %r10
    mov %r9, %r8
    mov 8(%rsp), %r9
enter_kernel:
    mov %rdi, %rax
    mov %rsi, %rdi
    mov %rdx, %rsi
    mov %rcx, %rdx
    syscall
    ret
