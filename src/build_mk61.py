#!/usr/bin/env python3
"""Собрать legacy/mk61.asm из модульных исходников."""
import os

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)

MODULES = [
    'print.asm', 'print3.asm', 'stack.asm', 'util7.asm', 'add.asm', 'util9.asm', 'util10.asm',
    'sub.asm', 'cmd_add.asm', 'align.asm', 'signop.asm', 'finish15.asm',
    'entry_begin.asm', 'entry_digit.asm', 'entry_point.asm', 'entry_finalize1.asm', 'entry_finalize2.asm',
    'entry_chs_eex.asm', 'entry_cx.asm', 'entry_enter.asm', 'pending_addr.asm', 'pending_reg.asm',
    'parser27.asm', 'parser28.asm', 'parser29.asm', 'parser30.asm', 'tables.asm', 'classify.asm',
    'display.asm', 'print_entry1.asm', 'print_entry2.asm',
    'mul_main.asm', 'mul_add_packed.asm', 'mul_getset.asm', 'mul_prop_unpack.asm',
    'cmd_mul.asm', 'execute43.asm', 'execute44.asm',
    'div_main.asm', 'div_step.asm', 'div_store_q.asm', 'div_cmp.asm', 'div_sub.asm',
    'div_put_digit.asm', 'div_finish.asm', 'cmd_div.asm',
    'print_number.asm', 'print_natural.asm', 'print_scientific.asm', 'find_digit.asm',
    'cmd_swap_rotate.asm','cmd_lstx_pi.asm','cmd_square.asm','save_y.asm','cmd_inv.asm','execute_high2.asm',
    'mapkey63.asm','mapkey64.asm',
    'reg_helpers.asm','cmd_store.asm','cmd_recall.asm','execute_high3.asm',
    'prog_helpers.asm','prog_misc.asm','special_keys.asm','complete_addr.asm','display_prg.asm',
    'run_program.asm','run_next.asm','flow_handler.asm','flow_two_byte.asm','flow_dispatch.asm',
    'cond_helpers.asm','decrement_first.asm','decrement_second.asm','return_stack.asm','mul_finish2.asm','mul_build_mant.asm',
    'reg_index.asm','small_int.asm','pointer_read.asm','pointer.asm','indirect_reg.asm','execute_indirect.asm',
    'indirect_flow.asm','if_cond_eval.asm','run_dispatch.asm',
    'interactive_flow.asm','interactive_loop.asm','entry_state.asm','entry_update.asm',
    'execute_scientific.asm','k_simple.asm','execute_math.asm','sqrt_main.asm',
    'k_int.asm','k_frac.asm','k_compare.asm','kmax.asm','shift_left.asm',
    'sqrt_compute.asm','sqrt_init.asm','sqrt_newton.asm',
    'regbank.asm','progbank.asm',
    'sqrt_correct.asm','save_zt.asm','sqrt_build_n.asm','sqrt_square.asm','sqrt_compare.asm',
    'copy_helpers.asm','sqrt_helpers2.asm','sqrt_incdec.asm','sqrt_adjust_s.asm',
    'copy_helpers2.asm','copy_helpers3.asm','const_helpers.asm','gl_setup.asm','gl_div.asm','gl_driver.asm','gl_stage_a.asm','gl_stage_b.asm','gl_stage_c.asm',
    'sci_common.asm','sci_make_int.asm','sci_floor.asm','sci_scale_check.asm','sci_ops1.asm','sci_ops2.asm','sci_ln_flow.asm','sci_ln_final.asm','sci_ln_entry.asm','sci_exp_reduce.asm','sci_exp_post.asm','sci_ln_compute.asm','sci_exp_compute.asm','sci_exp_entry.asm','execute_sci.asm','stackbank.asm','pow_entry.asm','pow_cont.asm','execute_k_extra.asm','k_helpers.asm','km_to_g.asm','kg_to_m.asm','kch_to_m.asm','kch_part2.asm','kch_part3.asm','kch_part4.asm','km_to_ch.asm','kmc_part_b1.asm','kmc_part_b2.asm','kmc_part_c.asm','kand.asm','kor.asm','kxor.asm','knot.asm','rnd_helpers.asm','key_rnd.asm','key_rnd2.asm','trig_const.asm','trig_helpers.asm','trig_helpers2.asm','atan_entry.asm','trig_dispatch.asm','trig_helpers3.asm','atan_big.asm','asin_core.asm','asin_entry.asm','acos_entry.asm','trig_classify.asm','trig_loaders.asm','trig_interior.asm','sqrt_raw.asm','trig_reduce.asm','trig_reduce2.asm','trig_reduce3.asm','tan_entry.asm','sin_entry.asm','cos_entry.asm','sin_post.asm','cos_post.asm','trig_special.asm','cos_post2.asm',
]


def read(name):
    with open(os.path.join(HERE, name), 'r', encoding='utf-8') as f:
        return f.read()


def main():
    parts = [
        '; МК-61 для Logic Arrows v2: эмулятор уровня команд\n',
        '.set_terminal_w 16\n',
        '.set_terminal_h 8\n',
        read('common.asm'),
        read('main.asm'),
    ]
    parts.extend(read(m) for m in MODULES)
    out = '\n'.join(parts)
    path = os.path.join(ROOT, 'legacy', 'mk61.asm')
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'w', encoding='utf-8') as f:
        f.write(out)
    print(f'written {path} ({len(out)} bytes)')


if __name__ == '__main__':
    main()
