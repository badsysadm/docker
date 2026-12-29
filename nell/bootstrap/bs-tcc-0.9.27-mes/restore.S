.text
.globl mes_rt_sigreturn
mes_rt_sigreturn:
    mov $15, %rax
    syscall

# Mes jmp_buf with space for all AMD64 callee-saved registers.
.globl setjmp
setjmp:
    mov %rbp, 0(%rdi)
    mov %rbx, 8(%rdi)
    mov %r12, 16(%rdi)
    mov %r13, 24(%rdi)
    mov %r14, 32(%rdi)
    mov %r15, 40(%rdi)
    mov (%rsp), %rax
    mov %rax, 48(%rdi)
    lea 8(%rsp), %rax
    mov %rax, 56(%rdi)
    xor %eax, %eax
    ret

.globl longjmp
longjmp:
    mov 0(%rdi), %rbp
    mov 8(%rdi), %rbx
    mov 16(%rdi), %r12
    mov 24(%rdi), %r13
    mov 32(%rdi), %r14
    mov 40(%rdi), %r15
    mov 56(%rdi), %rsp
    mov %esi, %eax
    test %eax, %eax
    jnz resume
    inc %eax
resume:
    jmp *48(%rdi)
