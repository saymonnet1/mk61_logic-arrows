; ===== Common area for MK-61 emulator (v2) =====
jmp main
STACK_BANK equ 146

; ---- common data chunk 1: exactly 56 bytes ----
numX db 0,0,0,0,0,0
numY db 0,0,0,0,0,0
numZ db 0,0,0,0,0,0
numT db 0,0,0,0,0,0
numX1 db 0,0,0,0,0,0
entry db 0,0,0,0,0,0
temp db 0,0,0,0,0,0
prod db 0,0,0,0,0,0,0,0
status db 0
status2 db 0
entry_count_point db 0xF0
entry_exp db 0
pc db 0
pending_base db 0
portpad db 0,0,0,0,0,0

; ---- bank-switching helpers with a bank-based call stack ----
do_call:
  ld d, 0x3F
  st a, call_tmp
  ldi a, STACK_BANK
  st a, 0x3F
  ld a, call_sp
  st d, a
  inc a
  st c, a
  inc a
  st a, call_sp
  ld a, call_tmp
  st a, 0x3F
  jmp b
do_return:
  ld a, call_sp
  dec a
  dec a
  st a, call_sp
  ldi b, STACK_BANK
  st b, 0x3F
  ld b, a
  inc a
  ld c, a
  st b, 0x3F
  jmp c

; ---- common data chunk 2 ----
tmp db 0
data_addr db 0
data_value db 0
ptr1 db 0
ptr2 db 0
call_sp db 128
call_tmp db 0
spare db 0
pow_xsave db 0,0,0,0,0,0
k_save db 0,0,0,0,0,0
k_tmp db 0,0,0,0,0,0
const_ptr db 0

; ---- scratch aliases used by arithmetic routines ----
ar_ptrA equ entry_exp
ar_ptrB equ entry_count_point
ar_ptrR equ tmp
ar_loop equ pending_base
ar_byteA equ data_addr
ar_byteB equ data_value
ar_carry equ numY+5
ar_low equ numY+4
ar_inner equ ptr2
n_count equ numY+3

; ---- status bit masks ----
ST_MODE equ 1
ST_LIFT equ 2
ST_ERROR equ 4
ST_ENTRY_ACTIVE equ 8
ST_ENTRY_PHASE equ 16
ST_ENTRY_NEG equ 32
ST_ENTRY_EXPNEG equ 64
ST_ENTRY_RESET_MASK equ 0x89
ST_FIN_CLEAR equ 0x85
ENTRY_COUNT_MASK equ 0x0F
ENTRY_POINT_MASK equ 0xF0
ENTRY_POINT_NONE equ 0xF0
ENTRY_EXP_MASK equ 0xC0
ENTRY_EXP_INC equ 0x40
ST2_PREFIX_MASK equ 0x0C
ST2_PREFIX_CLEAR equ 0xF3
ST2_PENDING_MASK equ 0x30
ST2_PENDING_CLEAR equ 0xCF
ST2_ANGLE_MASK equ 0x03
PREFIX_F equ 0x04
PREFIX_K equ 0x08
PENDING_REG equ 0x10
PENDING_ADDR equ 0x20
CMD_MODE_PRG equ 0xFE
CMD_MODE_RUN equ 0xFD
CMD_CANCEL equ 0xFC
CMD_INVALID equ 0xFF
; ---- multiplication scratch aliases ----
mul_ma equ numX
mul_shift equ entry_exp
mul_rep equ entry_count_point
mul_carry equ pending_base
mul_digit equ data_addr
mul_p equ data_value
mul_i equ tmp
mul_count equ ptr1
mul_k equ ptr2
; ---- division scratch aliases ----
div_dvs equ prod
div_rem equ numX
div_borrow equ entry_exp
div_count equ entry_count_point
div_tmp equ pending_base
div_tmp2 equ tmp
div_q0 equ numY+3
div_ridx equ numY+4
div_step equ numY+5
; ---- register-operation scratch aliases ----
reg_idx equ entry_count_point
reg_count equ entry_exp
prog_addr equ entry_exp
addr_first equ spare
ST_ADDR100 equ 0x80
sqrt_n equ numZ
sqrt_s equ numT+2
gl_param equ spare
