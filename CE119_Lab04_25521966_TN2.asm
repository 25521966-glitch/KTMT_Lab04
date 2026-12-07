
.data
pairs_m:    .word 0xFFFFFFFF, 0xFFFFFFFF
            .word 0x80000000, 0x80000000
            .word 0x7FFFFFFF, 0x80000000
            .word 25521966,   25521966      # N x N (MSSV 25521966)
            .word -25521966,  25521966      # (-N) x N
n_m:        .word 5
nl:         .asciiz "\n"

.text
.globl main
main:
        la    $s0, pairs_m          # con tro mang 5 cap so
        lw    $s1, n_m              # bien dem so cap

loop_tn2:
        beq   $s1, $zero, done_tn2
        lw    $s2, 0($s0)           # nap A
        lw    $s3, 4($s0)           # nap B

        # 1. Goi multu_sw (khong dau)
        move  $a0, $s2
        move  $a1, $s3
        jal   multu_sw
        move  $a0, $v1              # 32 bit cao
        move  $a1, $v0              # 32 bit thap
        jal   print_pair

        # 2. Doi chieu multu (phan cung)
        multu $s2, $s3
        mfhi  $a0
        mflo  $a1
        jal   print_pair

        # 3. Goi mult_sw (co dau)
        move  $a0, $s2
        move  $a1, $s3
        jal   mult_sw
        move  $a0, $v1              # 32 bit cao
        move  $a1, $v0              # 32 bit thap
        jal   print_pair

        # 4. Doi chieu mult (phan cung)
        mult  $s2, $s3
        mfhi  $a0
        mflo  $a1
        jal   print_pair

        # Xuong dong ngan cach tung cap kiem thu
        li    $v0, 4
        la    $a0, nl
        syscall

        addiu $s0, $s0, 8
        addiu $s1, $s1, -1
        j     loop_tn2

done_tn2:
        li    $v0, 10
        syscall

multu_sw:
        move  $v0, $zero            # tich thap = 0
        move  $v1, $zero            # tich cao = 0
        move  $t0, $a0              # so bi nhan thap = A
        move  $t1, $zero            # so bi nhan cao = 0
        li    $t2, 32               # 32 vong lap

mu_loop:
        beq   $t2, $zero, mu_done
        andi  $t3, $a1, 1           # lay bit 0 cua so nhan
        beq   $t3, $zero, mu_shift

        # Tich 64 bit = Tich 64 bit + So bi nhan 64 bit
        addu  $v0, $v0, $t0         # cong nua thap
        sltu  $t4, $v0, $t0         # co nho C tu nua thap sang nua cao
        addu  $v1, $v1, $t1         # cong nua cao
        addu  $v1, $v1, $t4         # cong them bit nho

mu_shift:
        # Dich trai So bi nhan 64 bit sang trai 1 bit
        srl   $t3, $t0, 31          # bit 31 cua nua thap
        sll   $t0, $t0, 1           # dich trai nua thap
        sll   $t1, $t1, 1           # dich trai nua cao
        or    $t1, $t1, $t3         # chuyen bit 31 vao bit 0 nua cao

        srl   $a1, $a1, 1           # dich phai so nhan 1 bit
        addiu $t2, $t2, -1
        j     mu_loop

mu_done:
        jr    $ra

mult_sw:
        addi  $sp, $sp, -8
        sw    $ra, 4($sp)
        sw    $s0, 0($sp)

        xor   $s0, $a0, $a1         # bit 31 cua $s0 = 1 neu A va B trai dau

        # Lay tri tuyet doi |A|
        bgez  $a0, ms_chk_b
        subu  $a0, $zero, $a0

ms_chk_b:
        # Lay tri tuyet doi |B|
        bgez  $a1, ms_call
        subu  $a1, $zero, $a1

ms_call:
        jal   multu_sw              # $v1:$v0 = |A| * |B|

        # Doi dau tich 64 bit (bu 2) neu A va B trai dau
        bgez  $s0, ms_done
        nor   $v0, $v0, $zero       # dao bit nua thap
        nor   $v1, $v1, $zero       # dao bit nua cao
        addiu $v0, $v0, 1           # cong 1 vao nua thap
        sltiu  $t0, $v0, 1           # nho neu $v0 quay ve 0
        addu  $v1, $v1, $t0         # cong nho vao nua cao

ms_done:
        lw    $s0, 0($sp)
        lw    $ra, 4($sp)
        addi  $sp, $sp, 8
        jr    $ra

print_pair:
        move  $t9, $a1
        li    $v0, 34               # in so nguyen dang hex
        syscall
        li    $a0, 32               # dau cach
        li    $v0, 11
        syscall
        move  $a0, $t9
        li    $v0, 34
        syscall
        li    $a0, 10               # xuong dong
        li    $v0, 11
        syscall
        jr    $ra