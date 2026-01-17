.data
msg_div_zero: .asciiz "Illegal Division By Zero"
msg_null_ptr: .asciiz "Invalid Pointer Dereference"
msg_bounds: .asciiz "Access Violation"

.text
.globl main

main:
    # foo:
foo:

    # Temp_0 := 27
    li $t0, 27

    # RETURN Temp_0
    move $v0, $t0    # return value
    jr $ra

    # main:
main:

    # Allocate x_8
    # Allocate x_8

    # foo()
    jal foo

    # x_8 := (null)
    sw null, x_8

    # Temp_1 := x_8
    lw $t0, x_8

    # Temp_1 := PrintInt()
    jal PrintInt
    move $t0, $v0

error_div_by_zero:
    la $a0, msg_div_zero
    li $v0, 4
    syscall
    li $v0, 10
    syscall

error_null_pointer:
    la $a0, msg_null_ptr
    li $v0, 4
    syscall
    li $v0, 10
    syscall

error_bounds:
    la $a0, msg_bounds
    li $v0, 4
    syscall
    li $v0, 10
    syscall


# Program exit
    li $v0, 10
    syscall
