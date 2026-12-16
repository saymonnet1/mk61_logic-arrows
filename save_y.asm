.bank 60
save_y:
  ld a, numY
  st a, tempY
  ld a, numY+1
  st a, tempY+1
  ld a, numY+2
  st a, tempY+2
  ld a, numY+3
  st a, tempY+3
  ld a, numY+4
  st a, tempY+4
  ld a, numY+5
  st a, tempY+5
  jmp do_return
restore_y:
  ld a, tempY
  st a, numY
  ld a, tempY+1
  st a, numY+1
  ld a, tempY+2
  st a, numY+2
  ld a, tempY+3
  st a, numY+3
  ld a, tempY+4
  st a, numY+4
  ld a, tempY+5
  st a, numY+5
  jmp do_return
tempY db 0,0,0,0,0,0
save_x:
  ld a, numX
  st a, tempX
  ld a, numX+1
  st a, tempX+1
  ld a, numX+2
  st a, tempX+2
  ld a, numX+3
  st a, tempX+3
  ld a, numX+4
  st a, tempX+4
  ld a, numX+5
  st a, tempX+5
  jmp do_return
restore_x:
  ld a, tempX
  st a, numX
  ld a, tempX+1
  st a, numX+1
  ld a, tempX+2
  st a, numX+2
  ld a, tempX+3
  st a, numX+3
  ld a, tempX+4
  st a, numX+4
  ld a, tempX+5
  st a, numX+5
  jmp do_return
tempX db 0,0,0,0,0,0
