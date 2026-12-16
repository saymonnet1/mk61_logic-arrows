.bank 1
main:
  ldi a, 1
  st a, 0x3F
  ldi a, 1
  st a, 0x3E
  ; case 1: entry=50, temp=25
  clr a
  st a, entry
  ldi a, 1
  st a, entry+1
  ldi a, 0x50
  st a, entry+2
  clr a
  st a, entry+3
  st a, entry+4
  st a, entry+5
  clr a
  st a, temp
  ldi a, 1
  st a, temp+1
  ldi a, 0x25
  st a, temp+2
  clr a
  st a, temp+3
  st a, temp+4
  st a, temp+5
  ldi a, 13
  ldi b, addsub_math
  ldi c, ret1
  jmp do_call
ret1:
  ldi a, 2
  ldi b, print_result
  ldi c, ret2
  jmp do_call
ret2:
  ldi a, 10
  st a, 0x3C
  ; case 2: entry=50, temp=-25
  clr a
  st a, entry
  ldi a, 1
  st a, entry+1
  ldi a, 0x50
  st a, entry+2
  clr a
  st a, entry+3
  st a, entry+4
  st a, entry+5
  ldi a, 1
  st a, temp
  ldi a, 1
  st a, temp+1
  ldi a, 0x25
  st a, temp+2
  clr a
  st a, temp+3
  st a, temp+4
  st a, temp+5
  ldi a, 13
  ldi b, addsub_math
  ldi c, ret3
  jmp do_call
ret3:
  ldi a, 2
  ldi b, print_result
  ldi c, ret4
  jmp do_call
ret4:
  ldi a, 10
  st a, 0x3C
  ; case 3: entry=25, temp=-50
  clr a
  st a, entry
  ldi a, 1
  st a, entry+1
  ldi a, 0x25
  st a, entry+2
  clr a
  st a, entry+3
  st a, entry+4
  st a, entry+5
  ldi a, 1
  st a, temp
  ldi a, 1
  st a, temp+1
  ldi a, 0x50
  st a, temp+2
  clr a
  st a, temp+3
  st a, temp+4
  st a, temp+5
  ldi a, 13
  ldi b, addsub_math
  ldi c, ret5
  jmp do_call
ret5:
  ldi a, 2
  ldi b, print_result
  ldi c, ret6
  jmp do_call
ret6:
  hlt
