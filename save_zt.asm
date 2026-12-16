.bank 113
save_z:
  ld a, numZ
  st a, szt_z0
  ld a, numZ+1
  st a, szt_z1
  ld a, numZ+2
  st a, szt_z2
  ld a, numZ+3
  st a, szt_z3
  ld a, numZ+4
  st a, szt_z4
  ld a, numZ+5
  st a, szt_z5
  jmp do_return
restore_z:
  ld a, szt_z0
  st a, numZ
  ld a, szt_z1
  st a, numZ+1
  ld a, szt_z2
  st a, numZ+2
  ld a, szt_z3
  st a, numZ+3
  ld a, szt_z4
  st a, numZ+4
  ld a, szt_z5
  st a, numZ+5
  jmp do_return
save_t:
  ld a, numT
  st a, szt_t0
  ld a, numT+1
  st a, szt_t1
  ld a, numT+2
  st a, szt_t2
  ld a, numT+3
  st a, szt_t3
  ld a, numT+4
  st a, szt_t4
  ld a, numT+5
  st a, szt_t5
  jmp do_return
restore_t:
  ld a, szt_t0
  st a, numT
  ld a, szt_t1
  st a, numT+1
  ld a, szt_t2
  st a, numT+2
  ld a, szt_t3
  st a, numT+3
  ld a, szt_t4
  st a, numT+4
  ld a, szt_t5
  st a, numT+5
  jmp do_return
szt_z0 db 0
szt_z1 db 0
szt_z2 db 0
szt_z3 db 0
szt_z4 db 0
szt_z5 db 0
szt_t0 db 0
szt_t1 db 0
szt_t2 db 0
szt_t3 db 0
szt_t4 db 0
szt_t5 db 0
