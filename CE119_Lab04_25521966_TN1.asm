
.data
pairs:      .word 0x7FFFFFFF, 0x00000001
            .word 0xFFFFFFFF, 0x00000001
            .word 0x80000000, 0x80000000
            .word 0x00000001, 0x00000002
            .word 0x12345678, 0x6DCBA988    
n_pairs:    .word 5

.text
.globl main
main:
        la    $s0, pairs            
        lw    $s1, n_pairs          

loop_tn1:
        beq   $s1, $zero, done_tn1
        lw    $a0, 0($s0)           # nap A
        lw    $a1, 4($s0)           # nap B
        jal   add_flags             # $v0 = A + B, $v1 = C + 2V

        move  $a0, $v0              # truyen tong vao $a0
        move  $a1, $v1              # truyen ma co vao $a1
        jal   print_pair            # in ket qua dang hex

        addiu $s0, $s0, 8           # sang cap ke tiep (2 word = 8 byte)
        addiu $s1, $s1, -1
        j     loop_tn1

done_tn1:
        li    $v0, 10               # ket thuc chuong trinh
        syscall

add_flags:
        addu  $v0, $a0, $a1         # 1: tong 32 bit khong bay tran
        sltu  $v1, $v0, $a0         # 2: co nho C = 1 neu tong < A (khong dau)
        xor   $t0, $a0, $a1         # 3: bit 31 = 0 neu A va B cung dau
        nor   $t0, $t0, $zero       # 4: bit 31 = 1 neu A va B cung dau
        xor   $t1, $v0, $a0         # 5: bit 31 = 1 neu tong doi dau so voi A
        and   $t0, $t0, $t1         # 6: bit 31 = co tran V
        srl   $t0, $t0, 31          # 7: dua V ve bit 0
        sll   $t0, $t0, 1           # 8: tinh 2V
        or    $v1, $v1, $t0         # 9: $v1 = C + 2V
        jr    $ra                   # 10: tra ve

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