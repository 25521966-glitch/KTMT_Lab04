
.data
div_pairs:  .word 100, 7
            .word 0xFFFFFFFF, 10
            .word 7, 10
            .word 25521966, 10          # N : 10 (MSSV 25521966)
            .word 12345, 0
n_div:      .word 5

utoa_vals:  .word 0, 7, 10, 4294967295, 25521966, 1000000006
n_utoa:     .word 6
buf:        .space 16
slash:      .asciiz " / "
nl:         .asciiz "\n"

.text
.globl main
main:
        la    $s0, div_pairs
        lw    $s1, n_div

loop_div:
        beq   $s1, $zero, sec_utoa
        lw    $s2, 0($s0)               # so bi chia A
        lw    $s3, 4($s0)               # so chia B

        move  $a0, $s2
        move  $a1, $s3
        jal   divu_sw
        move  $a0, $v0                  # thuong
        move  $a1, $v1                  # so du
        jal   print_pair

        divu  $s2, $s3
        mflo  $a0                       # thuong
        mfhi  $a1                       # so du
        jal   print_pair

        li    $v0, 4
        la    $a0, nl
        syscall

        addiu $s0, $s0, 8
        addiu $s1, $s1, -1
        j     loop_div

sec_utoa:
        la    $s0, utoa_vals
        lw    $s1, n_utoa

loop_utoa:
        beq   $s1, $zero, done_tn3
        lw    $s2, 0($s0)               # gia tri can doi

        move  $a0, $s2
        la    $a1, buf
        jal   utoa

        li    $v0, 4
        la    $a0, buf                  # in chuoi do utoa tao
        syscall
        la    $a0, slash                # in " / "
        syscall
        li    $v0, 36                   # in so khong dau bang syscall 36
        move  $a0, $s2
        syscall
        li    $v0, 4
        la    $a0, nl
        syscall

        addiu $s0, $s0, 4
        addiu $s1, $s1, -1
        j     loop_utoa

done_tn3:
        li    $v0, 10
        syscall

divu_sw:
        bne   $a1, $zero, du_init
        li    $v0, 0xFFFFFFFF
        move  $v1, $a0
        jr    $ra

du_init:
        move  $v0, $zero                # thuong = 0
        move  $t0, $a0                  # so du thap = A
        move  $t1, $zero                # so du cao = 0
        move  $t2, $zero                # so chia thap = 0
        move  $t3, $a1                  # so chia cao = B
        li    $t4, 33                   # 33 buoc

du_loop:
        beq   $t4, $zero, du_done
        sll   $v0, $v0, 1               # dich trai thuong 1 bit

        sltu  $t5, $t1, $t3             # neu rem_hi < div_hi -> div > rem
        bne   $t5, $zero, du_shift
        bne   $t1, $t3, du_sub          # neu rem_hi > div_hi -> tru
        sltu  $t5, $t0, $t2             # neu rem_lo < div_lo -> div > rem
        bne   $t5, $zero, du_shift

du_sub:
        sltu  $t5, $t0, $t2             # co muon tu nua thap
        subu  $t0, $t0, $t2             # tru nua thap
        subu  $t1, $t1, $t3             # tru nua cao
        subu  $t1, $t1, $t5             # tru them co muon
        ori   $v0, $v0, 1               # dat bit 0 thuong = 1

du_shift:
        sll   $t5, $t3, 31              # bit 0 cua nua cao
        srl   $t2, $t2, 1               # dich phai nua thap
        or    $t2, $t2, $t5             # dua bit 0 nua cao vao bit 31 nua thap
        srl   $t3, $t3, 1               # dich phai nua cao

        addiu $t4, $t4, -1
        j     du_loop

du_done:
        move  $v1, $t0                  # $v1 = so du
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

        move  $s0, $a0                  # gia tri can doi
        move  $s1, $a1                  # dia chi dau vung dem
        move  $s2, $a1                  # con tro ghi tung ky tu

ut_loop:
        move  $a0, $s0
        li    $a1, 10
        jal   divu_sw                   # $v0 = thuong, $v1 = so du
        move  $s0, $v0
        addiu $v1, $v1, 48              # chuyen thanh ky tu ASCII ('0' + rem)
        sb    $v1, 0($s2)
        addiu $s2, $s2, 1
        bne   $s0, $zero, ut_loop

        sb    $zero, 0($s2)             # ghi byte ket thuc chuoi '\0'
        subu  $v0, $s2, $s1             # tinh so chu so
        move  $s0, $v0                  # giu so chu so qua loi goi rev_range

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

utoa_hw:
        addi  $sp, $sp, -16
        sw    $ra, 12($sp)
        sw    $s0, 8($sp)
        sw    $s1, 4($sp)
        sw    $s2, 0($sp)

        move  $s0, $a0
        move  $s1, $a1
        move  $s2, $a1

uh_loop:
        li    $t0, 10
        divu  $s0, $t0
        mflo  $s0
        mfhi  $v1
        addiu $v1, $v1, 48
        sb    $v1, 0($s2)
        addiu $s2, $s2, 1
        bne   $s0, $zero, uh_loop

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

print_pair:
        move  $t9, $a1
        li    $v0, 34                   # in so nguyen dang hex
        syscall
        li    $a0, 32                   # dau cach
        li    $v0, 11
        syscall
        move  $a0, $t9
        li    $v0, 34
        syscall
        li    $a0, 10                   # xuong dong
        li    $v0, 11
        syscall
        jr    $ra