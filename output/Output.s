.data
msg_div_zero: .asciiz "Illegal Division By Zero"
msg_null_ptr: .asciiz "Invalid Pointer Dereference"
msg_bounds: .asciiz "Access Violation"

.text
.globl main

main:
    # main:
main:

    # Allocate x_7
    # Allocate x_7

    # Temp_0 := 5
    li $t1, 5

    # x_7 := Temp_0
    sw $t1, x_7

    # Allocate y_8
    # Allocate y_8

    # Temp_1 := 10
    li $t1, 10

    # y_8 := Temp_1
    sw $t1, y_8

    # Allocate z_9
    # Allocate z_9

    # Temp_3 := x_7
    lw $t0, x_7

    # Temp_4 := y_8
    lw $t2, y_8

    # Temp_2 := Temp_3 + Temp_4
    # Saturated addition
    add $t0, $t0, $t2
    li $at, 32767
    bgt $t0, $at, saturate_add_max_0
    li $at, -32768
    blt $t0, $at, saturate_add_min_1
    j saturate_add_done_2
saturate_add_max_0:
    li $t0, 32767
    j saturate_add_done_2
saturate_add_min_1:
    li $t0, -32768
saturate_add_done_2:

    # z_9 := Temp_2
    sw $t0, z_9

    # Temp_5 := z_9
    lw null, z_9

    # PrintInt(Temp_5)
    jal PrintInt
    move null, $v0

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
