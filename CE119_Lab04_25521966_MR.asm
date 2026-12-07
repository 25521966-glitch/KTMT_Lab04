
.data
sdiv_pairs: .word 7, 2
            .word -7, 2
            .word 7, -2
            .word -7, -2
            .word 0x80000000, -1
n_sdiv:     .word 5

itoa_vals:  .word 0, -7, 25521966, -25521966, -2147483648
n_itoa:     .word 5

buf:        .space 16
comma:      .asciiz ", "
sep:        .asciiz "  |  div: "
slash:      .asciiz " / "
nl:         .asciiz "\n"

.text
.globl main
main:
        
        la    $s0, sdiv_pairs
        lw    $s1, n_sdiv

loop_sdiv:
        beq   $s1, $zero, sec_itoa
        lw    $s2, 0($s0)               # A (so bi chia co dau)
        lw    $s3, 4($s0)               # B (so chia co dau)

        # Goi div_sw
        move  $a0, $s2
        move  $a1, $s3
        jal   div_sw                    # $v0 = thuong, $v1 = so du
        move  $t0, $v0
        move  $t1, $v1

        # In ket qua div_sw (dang thap phan: thuong, so du)
        li    $v0, 1
        move  $a0, $t0
        syscall
        li    $v0, 4
        la    $a0, comma
        syscall
        li    $v0, 1
        move  $a0, $t1
        syscall

        # Doi chieu voi lenh div cua MARS
        li    $v0, 4
        la    $a0, sep
        syscall

        div   $s2, $s3
        mflo  $a0
        li    $v0, 1
        syscall
        li    $v0, 4
        la    $a0, comma
        syscall
        mfhi  $a0
        li    $v0, 1
        syscall

        li    $v0, 4
        la    $a0, nl
        syscall

        addiu $s0, $s0, 8
        addiu $s1, $s1, -1
        j     loop_sdiv

        # ----------------------------------------------------------------------
        # 2. KIEM THU DOI SO CO DAU SANG CHUOI (itoa)
        # ----------------------------------------------------------------------
sec_itoa:
        li    $v0, 4
        la    $a0, nl
        syscall

        la    $s0, itoa_vals
        lw    $s1, n_itoa

loop_itoa:
        beq   $s1, $zero, done_mr
        lw    $s2, 0($s0)

        move  $a0, $s2
        la    $a1, buf
        jal   itoa

        li    $v0, 4
        la    $a0, buf                  # chuoi do itoa tao
        syscall
        la    $a0, slash
        syscall
        li    $v0, 1                    # in so co dau bang syscall 1 de doi chieu
        move  $a0, $s2
        syscall
        li    $v0, 4
        la    $a0, nl
        syscall

        addiu $s0, $s0, 4
        addiu $s1, $s1, -1
        j     loop_itoa

done_mr:
        li    $v0, 10
        syscall

#----------------------------------------------------------------
# div_sw: chia 32 bit co dau theo slide (thu tuc khong la)
#   tham so : $a0 = A (so bi chia), $a1 = B (so chia)
#   tra ve  : $v0 = thuong, $v1 = so du (= A - thuong * B)
#   thanh ghi: $s0 (luu A), $s1 (luu B), $s2 (dau/thuong), $ra
#----------------------------------------------------------------
div_sw:
        bne   $a1, $zero, ds_start
        li    $v0, 0xFFFFFFFF
        move  $v1, $a0
        jr    $ra

ds_start:
        addi  $sp, $sp, -16
        sw    $ra, 12($sp)
        sw    $s0, 8($sp)
        sw    $s1, 4($sp)
        sw    $s2, 0($sp)

        move  $s0, $a0                  # luu A goc
        move  $s1, $a1                  # luu B goc
        xor   $s2, $a0, $a1             # bit 31 = 1 neu A va B trai dau

        # Lay tri tuyet doi |A| va |B|
        bgez  $a0, ds_chk_b
        subu  $a0, $zero, $a0
ds_chk_b:
        bgez  $a1, ds_divu
        subu  $a1, $zero, $a1

ds_divu:
        jal   divu_sw                   # $v0 = |A| / |B|
        bgez  $s2, ds_rem
        subu  $v0, $zero, $v0           # dao dau thuong neu A va B trai dau

ds_rem:
        move  $s2, $v0                  # luu thuong co dau
        move  $a0, $s2
        move  $a1, $s1
        jal   mult_sw                   # $v0 = 32 bit thap cua (thuong * B)
        subu  $v1, $s0, $v0             # so du = A - thuong * B
        move  $v0, $s2                  # khoi phuc thuong vao $v0

        lw    $s2, 0($sp)
        lw    $s1, 4($sp)
        lw    $s0, 8($sp)
        lw    $ra, 12($sp)
        addi  $sp, $sp, 16
        jr    $ra

itoa:
        addi  $sp, $sp, -8
        sw    $ra, 4($sp)
        sw    $s0, 0($sp)

        move  $s0, $zero
        bgez  $a0, it_pos

        li    $t0, 45                   # ky tu '-'
        sb    $t0, 0($a1)
        addiu $a1, $a1, 1               # dich con tro vung dem sang phai 1 byte
        subu  $a0, $zero, $a0           # lay tri tuyet doi (xu ly dung ca -2147483648)
        li    $s0, 1                    # danh dau co them 1 ky tu dau '-'

it_pos:
        jal   utoa
        addu  $v0, $v0, $s0

        lw    $s0, 0($sp)
        lw    $ra, 4($sp)
        addi  $sp, $sp, 8
        jr    $ra

divu_sw:
        bne   $a1, $zero, du_init
        li    $v0, 0xFFFFFFFF
        move  $v1, $a0
        jr    $ra

du_init:
        move  $v0, $zero
        move  $t0, $a0
        move  $t1, $zero
        move  $t2, $zero
        move  $t3, $a1
        li    $t4, 33

du_loop:
        beq   $t4, $zero, du_done
        sll   $v0, $v0, 1

        sltu  $t5, $t1, $t3
        bne   $t5, $zero, du_shift
        bne   $t1, $t3, du_sub
        sltu  $t5, $t0, $t2
        bne   $t5, $zero, du_shift

du_sub:
        sltu  $t5, $t0, $t2
        subu  $t0, $t0, $t2
        subu  $t1, $t1, $t3
        subu  $t1, $t1, $t5
        ori   $v0, $v0, 1

du_shift:
        sll   $t5, $t3, 31
        srl   $t2, $t2, 1
        or    $t2, $t2, $t5
        srl   $t3, $t3, 1

        addiu $t4, $t4, -1
        j     du_loop

du_done:
        move  $v1, $t0
        jr    $ra

#----------------------------------------------------------------
# multu_sw: nhan dich-cong 32 x 32 -> 64 bit khong dau (thu tuc la)
#   tham so : $a0 = so bi nhan, $a1 = so nhan
#   tra ve  : $v0 = 32 bit thap, $v1 = 32 bit cao
#   thanh ghi: $t0..$t4
#----------------------------------------------------------------
multu_sw:
        move  $v0, $zero
        move  $v1, $zero
        move  $t0, $a0
        move  $t1, $zero
        li    $t2, 32

mu_loop:
        beq   $t2, $zero, mu_done
        andi  $t3, $a1, 1
        beq   $t3, $zero, mu_shift

        addu  $v0, $v0, $t0
        sltu  $t4, $v0, $t0
        addu  $v1, $v1, $t1
        addu  $v1, $v1, $t4

mu_shift:
        srl   $t3, $t0, 31
        sll   $t0, $t0, 1
        sll   $t1, $t1, 1
        or    $t1, $t1, $t3
        srl   $a1, $a1, 1
        addiu $t2, $t2, -1
        j     mu_loop

mu_done:
        jr    $ra

#----------------------------------------------------------------
# mult_sw: nhan 32 x 32 -> 64 bit co dau bu 2 (thu tuc khong la)
#   tham so : $a0 = A, $a1 = B
#   tra ve  : $v0 = 32 bit thap, $v1 = 32 bit cao
#   thanh ghi: $s0, $t0, $ra
#----------------------------------------------------------------
mult_sw:
        addi  $sp, $sp, -8
        sw    $ra, 4($sp)
        sw    $s0, 0($sp)

        xor   $s0, $a0, $a1
        bgez  $a0, ms_chk_b
        subu  $a0, $zero, $a0
ms_chk_b:
        bgez  $a1, ms_call
        subu  $a1, $zero, $a1
ms_call:
        jal   multu_sw
        bgez  $s0, ms_done
        nor   $v0, $v0, $zero
        nor   $v1, $v1, $zero
        addiu $v0, $v0, 1
        sltu  $t0, $v0, 1
        addu  $v1, $v1, $t0
ms_done:
        lw    $s0, 0($sp)
        lw    $ra, 4($sp)
        addi  $sp, $sp, 8
        jr    $ra

rev_range:
rr_loop:
        sltu  $t0, $a1, $a2
        beq   $t0, $zero, rr_done
        lbu   $t0, 0($a1)
        lbu   $t1, 0($a2)
        sb    $t1, 0($a1)
        sb    $t0, 0($a2)
        addiu $a1, $a1, 1
        addiu $a2, $a2, -1
        j     rr_loop
rr_done:
        jr    $ra

utoa:
        addi  $sp, $sp, -16
        sw    $ra, 12($sp)
        sw    $s0, 8($sp)
        sw    $s1, 4($sp)
        sw    $s2, 0($sp)

        move  $s0, $a0
        move  $s1, $a1
        move  $s2, $a1

ut_loop:
        move  $a0, $s0
        li    $a1, 10
        jal   divu_sw
        move  $s0, $v0
        addiu $v1, $v1, 48
        sb    $v1, 0($s2)
        addiu $s2, $s2, 1
        bne   $s0, $zero, ut_loop

        sb    $zero, 0($s2)
        subu  $v0, $s2, $s1
        move  $s0, $v0

        move  $a0, $s1
        move  $a1, $s1
        addiu $a2, $s2, -1
        jal   rev_range

        move  $v0, $s0
        lw    $s2, 0($sp)
        lw    $s1, 4($sp)
        lw    $s0, 8($sp)
        lw    $ra, 12($sp)
        addi  $sp, $sp, 16
        jr    $ra