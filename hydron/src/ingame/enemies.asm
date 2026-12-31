  ifnd       ENEMIES_ASM
ENEMIES_ASM equ 1

  include    "src/ingame.i"

enemies_init:
  ; init enemy-structs
  lea.l      ig_om_enemies(a4),a0
  moveq.l    #EnemiesCount-1,d7
.init_structs_loop:
  bsr        bob_clear
  clr.l      enemy_enemytype_pointer(a0)
  clr.l      enemy_bounding_box(a0)
  clr.l      enemy_bounding_box+4(a0)
  clr.w      enemy_var_block(a0)
  lea.l      enemy_sizeof(a0),a0
  dbf        d7,.init_structs_loop

  ; init ig_om_enemies_framebuffer_offsets
  lea.l      ig_om_enemies_framebuffer_offsets(a4),a0
  move.w     #IgScreenHeight-1,d7
  move.l     #IgScreenWidthBytes*IgScreenBitPlanes,d1
  moveq.l    #0,d0
.init_offsets_table_loop:
  move.l     d0,(a0)+
  add.l      d1,d0
  dbf        d7,.init_offsets_table_loop

  ; enemy spawn info
  move.l     #"MAPT",d0
  bsr        datafiles_get_pointer
  move.l     df_idx_ptr_rawdata(a0),a1
  lea.l      df_idx_metadata(a0),a0
  move.l     df_tld_plf_rawsize(a0),d0
  move.l     df_tld_enm_rawsize(a0),d1
  add.l      d0,a1
  move.l     a1,ig_om_enemies_spawn_data_pointer(a4)
  move.l     a1,ig_om_enemies_spawn_data_pointer_initial(a4)
  add.l      d1,a1
  move.l     a1,ig_om_enemies_spawn_data_end_pointer(a4)

  ; init enemy spawn info / replace movement id with pointer
  move.l     ig_om_enemies_spawn_data_pointer(a4),a1
  move.l     ig_om_enemies_spawn_data_end_pointer(a4),d7
.init_spawn_info_loop:
  move.l     df_tld_enm_movement(a1),d0
  beq.s      .init_spawn_info_loop_next
  bsr        datafiles_get_pointer
  move.l     a0,df_tld_enm_movement(a1)
.init_spawn_info_loop_next:
  lea.l      df_tld_enm_sizeof(a1),a1
  cmp.l      a1,d7
  bne.s      .init_spawn_info_loop

  ; init enemytypes and bobtypes
  move.l     ig_om_enemies_spawn_data_pointer(a4),a1
  move.l     ig_om_enemies_spawn_data_end_pointer(a4),d7
.init_types_loop:
  cmp.l      a1,d7
  beq.s      .init_types_loop_end
  ; pointer to enemytype-struct
  move.l     df_tld_enm_enemytype(a1),d0
  bsr        datafiles_get_pointer
  move.l     df_idx_ptr_rawdata(a0),a2
  move.l     a2,df_tld_enm_enemytype(a1)
  ; pointer to bobtype-struct
  move.l     enemytype_bobtype_id(a2),d0
  bsr        datafiles_get_pointer
  move.l     df_idx_ptr_rawdata(a0),a3
  move.l     a3,enemytype_bobtype_pointer(a2)
  ; pointer to gfx-struct
  move.l     bobtype_gfx_id(a3),d0
  bsr        datafiles_get_pointer
  move.l     df_idx_ptr_rawdata(a0),d0
  move.l     d0,bobtype_data_pointer(a3)
  lea.l      df_idx_metadata(a0),a0
  add.l      df_iff_rawsize(a0),d0
  move.l     d0,bobtype_mask_pointer(a3)
  move.l     bobtype_gfx_hit_id(a3),d0
  beq.s      .no_hit_gfx
  bsr        datafiles_get_pointer
  move.l     df_idx_ptr_rawdata(a0),d0
  move.l     d0,bobtype_hit_data_pointer(a3)
.no_hit_gfx:
  ; pointer to bullettype struct
  move.l     enemytype_bullettype_id(a2),d0
  beq.s      .init_types_loop_next
  bsr        datafiles_get_pointer
  move.l     df_idx_ptr_rawdata(a0),enemytype_bullettype_pointer(a2)
  ; next
.init_types_loop_next:
  lea.l      df_tld_enm_sizeof(a1),a1
  bra.s      .init_types_loop
.init_types_loop_end:

  ; init enemybullet structs
  move.l     #"EBDL",d0
  bsr        datafiles_get_pointer
  move.l     df_idx_ptr_rawdata(a0),a1
  move.w     (a1)+,d7
  subq.w     #1,d7
.init_bullets_loop:
  move.l     (a1)+,d0
  bsr        datafiles_get_pointer
  move.l     df_idx_ptr_rawdata(a0),a2

  ; set enemytype pointer
  move.l     df_tld_enm_enemytype(a2),d0
  bsr        datafiles_get_pointer
  move.l     df_idx_ptr_rawdata(a0),a3
  move.l     a3,df_tld_enm_enemytype(a2)

  ; set bobtype pointer
  move.l     enemytype_bobtype_id(a3),d0
  bsr        datafiles_get_pointer
  move.l     df_idx_ptr_rawdata(a0),a0
  move.l     a0,enemytype_bobtype_pointer(a3)

  ; set pointer to gfx (only for normal and not for being hit, because bullets can't be hit)
  move.l     bobtype_gfx_id(a0),d0
  bsr        datafiles_get_pointer
  move.l     enemytype_bobtype_pointer(a3),a3
  move.l     df_idx_ptr_rawdata(a0),d0
  move.l     d0,bobtype_data_pointer(a3)
  lea.l      df_idx_metadata(a0),a0
  add.l      df_iff_rawsize(a0),d0
  move.l     d0,bobtype_mask_pointer(a3)

  ; set direction pointers
  moveq.l    #EnemyBulletDirections-1,d6
  lea.l      enemybullet_directions(a2),a3
.init_bullets_directions_loop:
  move.l     (a3),d0
  bsr        datafiles_get_pointer
  move.l     a0,(a3)+                                                       ; metadata pointer (needed by spawn code), not raw data pointer 
  dbf        d6,.init_bullets_directions_loop

  ; next bullet definition
  dbf        d7,.init_bullets_loop

  ; init finished
  rts

enemies_spawn:
  move.l     ig_om_enemies_spawn_data_pointer(a4),a2
  move.l     ig_om_enemies_spawn_data_end_pointer(a4),d6
  cmp.l      d6,a2
  beq.s      .no_more_spawns

.spawn_loop:
  ; check for spawns to process
  move.l     df_tld_enm_level_ypos(a2),d0
  cmp.l      ig_om_background_level_ypos(a4),d0
  blt.s      .no_more_spawns
  bsr.s      enemies_spawn_one

.next_spawn_info:
  lea.l      df_tld_enm_sizeof(a2),a2
  cmp.l      a2,d6
  bne.s      .spawn_loop

.no_more_spawns:
  move.l     a2,ig_om_enemies_spawn_data_pointer(a4)
  rts

; in:
;   a2 - pointer to spawn info struct (see df_tld_enm_sizeof)
enemies_spawn_one:
  movem.l    d0/d7/a0-a1/a3,-(sp)
  ; find empty spot
  lea.l      ig_om_enemies(a4),a1
  moveq.l    #EnemiesCount-1,d7
  moveq.l    #-1,d0
.find_empty_spot_loop:
  cmp.w      bob_status(a1),d0
  beq.s      .add_enemy
  lea.l      enemy_sizeof(a1),a1
  dbf        d7,.find_empty_spot_loop
  ; no empty spot found
  bra.s      .exit

.add_enemy:
  move.w     #BobStatusActive,bob_status(a1)
  move.l     df_tld_enm_xpos(a2),bob_xpos(a1)
  move.l     df_tld_enm_ypos(a2),bob_ypos(a1)
  move.l     df_tld_enm_enemytype(a2),a0
  move.l     a0,enemy_enemytype_pointer(a1)
  move.w     enemytype_hitpoints(a0),enemy_hitpoints(a1)
  move.l     enemytype_bobtype_pointer(a0),bob_bobtype_pointer(a1)
  move.b     enemytype_layer(a0),bob_layer(a1)
  clr.w      bob_anim_offset+2(a1)
  clr.l      enemy_move_next_step(a1)
  clr.w      enemy_framecounter(a1)
  clr.w      enemy_shoot_delaycounter(a1)
  move.w     #enemytype_shoot_initial_delay,enemy_offset_shoot_delay(a1)
  clr.w      enemy_var_block(a1)
  ; if movement table is present, initialize necessary fields
  move.l     df_tld_enm_movement(a2),d0
  beq.s      .exit
  move.l     d0,a0
  move.l     df_idx_ptr_rawdata(a0),a3
  move.l     a3,enemy_move_next_step(a1)
  add.l      df_idx_metadata+df_svgp_size(a0),a3
  move.l     a3,enemy_move_end_of_table(a1)
.exit:
  movem.l    (sp)+,d0/d7/a0-a1/a3
  rts

enemies_update:
  bsr        enemies_spawn

  ; move enemies
  lea.l      ig_om_enemies(a4),a0
  moveq.l    #EnemiesCount-1,d7
.update_loop:
  cmp.w      #BobStatusActive,bob_status(a0)
  bne        .update_loop_next

  add.w      #1,enemy_framecounter(a0)
  move.l     enemy_enemytype_pointer(a0),a1

  ; if enemy is a shooter, spawn bullet when necessary
  move.l     enemytype_bullettype_pointer(a1),d0
  beq        .update_loop_end_of_shooter
  add.w      #1,enemy_shoot_delaycounter(a0)
  move.w     enemy_offset_shoot_delay(a0),d2
  move.w     (a1,d2.w),d1
  cmp.w      enemy_shoot_delaycounter(a0),d1
  bgt        .update_loop_end_of_shooter
  ; new bullet must be spawned
  clr.w      enemy_shoot_delaycounter(a0)
  move.w     #enemytype_shoot_delay,enemy_offset_shoot_delay(a0)
  move.l     d0,a2
  ; hotspot (center) of player ship
  move.w     ig_om_player_xpos(a4),d2
  add.w      #PlayerShipWidth/2,d2
  move.w     ig_om_player_ypos(a4),d3
  add.w      #PlayerShipHeight/2,d3
  ; find correct starting point
  cmp.w      enemy_bounding_box+coll_bounding_box_y2(a0),d3
  bge.s      .update_loop_bottom
  cmp.w      enemy_bounding_box+coll_bounding_box_y1(a0),d3
  blt.s      .update_loop_top
  cmp.w      enemy_bounding_box+coll_bounding_box_x2(a0),d2
  bge.s      .update_loop_right
  ; move left side of enemy bbox in d0,d1
  move.w     enemy_bounding_box+coll_bounding_box_x1(a0),d0
  move.w     enemy_bounding_box+coll_bounding_box_y2(a0),d1
  sub.w      enemy_bounding_box+coll_bounding_box_y1(a0),d1
  lsr.w      #1,d1
  add.w      bob_ypos(a0),d1
  bra.s      .update_loop_call_calc_direction
.update_loop_right:
  ; move right side of enemy bbox in d0,d1
  move.w     enemy_bounding_box+coll_bounding_box_x2(a0),d0
  move.w     enemy_bounding_box+coll_bounding_box_y2(a0),d1
  sub.w      enemy_bounding_box+coll_bounding_box_y1(a0),d1
  lsr.w      #1,d1
  add.w      bob_ypos(a0),d1
  bra.s      .update_loop_call_calc_direction
.update_loop_top:
  ; move top side of enemy bbox in d0,d1
  move.w     enemy_bounding_box+coll_bounding_box_x2(a0),d0
  sub.w      enemy_bounding_box+coll_bounding_box_x1(a0),d0
  lsr.w      #1,d0
  add.w      bob_xpos(a0),d0
  move.w     enemy_bounding_box+coll_bounding_box_y1(a0),d1
  bra.s      .update_loop_call_calc_direction
.update_loop_bottom:
  ; move bottom side of enemy bbox in d0,d1
  move.w     enemy_bounding_box+coll_bounding_box_x2(a0),d0
  sub.w      enemy_bounding_box+coll_bounding_box_x1(a0),d0
  lsr.w      #1,d0
  add.w      bob_xpos(a0),d0
  move.w     enemy_bounding_box+coll_bounding_box_y2(a0),d1
.update_loop_call_calc_direction:
  ; find direction of bullet - use middle of enemy and player ship as reference points
  move.w     d0,df_tld_enm_xpos(a2)                                         ; no fraction in spawn struct
  move.w     d1,df_tld_enm_ypos(a2)                                         ; no fraction in spawn struct
  bsr        .calc_direction
  move.l     enemybullet_directions(a2,d0.w),df_tld_enm_movement(a2)
  ; spawn bullet
  bsr        enemies_spawn_one
.update_loop_end_of_shooter:

  ; if scrolling is active and layer is GROUND, move the enemy down by one pixel
  tst.b      ig_om_background_do_scroll(a4)
  beq.s      .update_loop_end_of_ground_scroll_add
  cmp.b      #EnemyLayerGround,bob_layer(a0)
  bne.s      .update_loop_end_of_ground_scroll_add
  add.w      #1,bob_ypos(a0)
.update_loop_end_of_ground_scroll_add:

  ; call movement subroutine
  moveq.l    #0,d0
  move.b     enemytype_movement(a1),d0
  lsl.w      #3,d0                                                          ; every movement call takes 8 bytes (4 bytes bsr, 2 bytes bra.s and 2 bytes nop)
  lea.l      .update_loop_call_move_subroutines(pc),a2
  add.l      d0,a2
  jmp        (a2)
.update_loop_call_move_subroutines:
  bsr        enemies_movement_none
  bra.s      .update_loop_check_for_removal
  nop
  bsr        enemies_movement_flying_rotating
  bra.s      .update_loop_check_for_removal
  nop
  bsr        enemies_movement_flying_animloop
  bra.s      .update_loop_check_for_removal
  nop

.update_loop_check_for_removal:
  tst.b      d0 
  beq.s      .update_loop_update_bounding_box
  ; check if bob is no longer drawn, means it exited the visible screen, means it can be removed
  move.w     bob_restore_1a+bob_restore_bltsize(a0),d0
  swap       d0
  move.w     bob_restore_2a+bob_restore_bltsize(a0),d0
  tst.l      d0
  bne.s      .update_loop_update_bounding_box
  ; remove enemy/bob
  bsr        bob_clear_quick

.update_loop_update_bounding_box:
  ; update bounding box for current enemy
  move.l     enemy_enemytype_pointer(a0),a2
  lea.l      enemytype_bounding_box(a2),a2
  move.w     (a2)+,d0
  move.w     (a2)+,d1
  move.w     (a2)+,d2
  move.w     (a2),d3
  move.w     bob_xpos(a0),d6
  add.w      d6,d0
  add.w      d6,d2
  move.w     bob_ypos(a0),d6
  add.w      d6,d1
  add.w      d6,d3
  lea.l      enemy_bounding_box(a0),a2
  move.w     d0,(a2)+
  move.w     d1,(a2)+
  move.w     d2,(a2)+
  move.w     d3,(a2)

.update_loop_next:
  lea.l      enemy_sizeof(a0),a0
  dbf        d7,.update_loop

  rts

; in:
;   d0.w - enemy xpos
;   d1.w - enemy ypos
;   d2.w - player xpos
;   d3.w - player ypos
; out:
;   d0.w - direction (0-15 (multiplied by 4); clockwise with 0 = right, 4 = down, 8 = left, 12 = up)
.calc_direction:
  ; calc diff
  sub.w      d0,d2
  sub.w      d1,d3

  ; d5 = target offset for lookup table (octant in bits 4..2 and sector (22.5 degree fragment of secor) in bits 1..0)
  moveq.l    #0,d5

  ; find octant
  tst.w      d2
  bpl.s      .calc_direction_dx_pos
  neg.w      d2
  moveq      #16,d5                                                         ; aka "bset #4,d5" but faster
.calc_direction_dx_pos:
  tst.w      d3
  bpl.s      .calc_direction_dy_pos
  neg.w      d3
  bset       #3,d5
.calc_direction_dy_pos:
  cmp.w      d2,d3
  ble.s      .calc_direction_no_swap
  exg        d2,d3
  bset       #2,d5
.calc_direction_no_swap:

  ; both points are the same => immediate lookup
  tst.w      d2
  beq.s      .calc_direction_lookup

  ; find sector
  lsl.w      #2,d3
  cmp.w      d2,d3
  blt.s      .calc_direction_lookup                                         ; sector 0
  addq.w     #1,d5
  move.w     d2,d4
  add.w      d2,d2
  add.w      d4,d2
  cmp.w      d2,d3
  blt.s      .calc_direction_lookup                                         ; sector 1
  addq.w     #1,d5                                                          ; sector 2

.calc_direction_lookup:
  lea        .calc_direction_lookup_table(pc),a3
  moveq.l    #0,d0
  move.b     (a3,d5.w),d0
  rts

; last byte of each line is padding
.calc_direction_lookup_table:
  dc.b       0*4,  1*4,  2*4,  0                                            ; octant 0: Right -> Down-Right (0° .. 45°)
  dc.b       4*4,  3*4,  2*4,  0                                            ; octant 1: Down  -> Down-Right (90° .. 45°)
  dc.b       0*4,  15*4, 14*4, 0                                            ; octant 2: Right -> Up-Right   (0° .. 315°)
  dc.b       12*4, 13*4, 14*4, 0                                            ; octant 3: Up    -> Up-Right   (270° .. 315°)
  dc.b       8*4,  7*4,  6*4,  0                                            ; octant 4: Left  -> Down-Left  (180° .. 135°)
  dc.b       4*4,  5*4,  6*4,  0                                            ; octant 5: Down  -> Down-Left  (90° .. 135°)
  dc.b       8*4,  9*4,  10*4, 0                                            ; octant 6: Left  -> Up-Left    (180° .. 225°)
  dc.b       12*4, 11*4, 10*4, 0                                            ; octant 7: Up    -> Up-Left    (270° .. 225°)

enemies_restore:
  move.l     ig_om_bob_targetbuffer(a4),a1                                  ; base pointer of target buffer
  move.l     ig_om_buffer_three(a4),a2                                      ; base pointer of source buffer

  lea.l      ig_om_enemies(a4),a0
  moveq.l    #EnemiesCount-1,d7
.restore_loop:
  tst.w      bob_status(a0)
  blt.s      .do_not_restore
  bsr        bob_restore
.do_not_restore:
  lea.l      enemy_sizeof(a0),a0
  dbf        d7,.restore_loop
  rts

enemies_ground_draw:
  lea.l      ig_om_enemies(a4),a0
  moveq.l    #EnemiesCount-1,d7
.draw_loop_ground:
  tst.w      bob_status(a0)
  ble.s      .do_not_draw_ground
  cmp.b      #EnemyLayerGround,bob_layer(a0)
  bne.s      .do_not_draw_ground
  bsr        bob_draw
.do_not_draw_ground:
  lea.l      enemy_sizeof(a0),a0
  dbf        d7,.draw_loop_ground

  move.l     chip_mem_ptr(pc),a5
  rts

enemies_air_draw:
  lea.l      ig_om_enemies(a4),a0
  moveq.l    #EnemiesCount-1,d7
.draw_loop_air:
  tst.w      bob_status(a0)
  ble.s      .do_not_draw_air
  cmp.b      #EnemyLayerAir,bob_layer(a0)
  bne.s      .do_not_draw_air
  bsr        bob_draw
.do_not_draw_air:
  lea.l      enemy_sizeof(a0),a0
  dbf        d7,.draw_loop_air

  move.l     chip_mem_ptr(pc),a5
  rts

; skip spawn info structs that are not needed according to ig_om_background_level_ypos
enemies_fast_forward:
  move.l     ig_om_background_level_ypos(a4),d1
  move.l     ig_om_enemies_spawn_data_pointer_initial(a4),a1
  move.l     ig_om_enemies_spawn_data_end_pointer(a4),d7
.skip_spawn_info_loop:
  cmp.l      a1,d7
  beq.s      .exit
  move.l     df_tld_enm_level_ypos(a1),d0
  cmp.l      d0,d1
  bge.s      .exit
  lea.l      df_tld_enm_sizeof(a1),a1
  bra.s      .skip_spawn_info_loop

.exit:
  move.l     a1,ig_om_enemies_spawn_data_pointer(a4)
  rts

; INTERNAL USE ONLY - MOVEMENT ROUTINES - must move enemy and set anim step

; MUST NOT CHANGE: d7, a0, a4-a6
; in:
;   a0   - pointer to enemy struct
;   a1   - pointer to enemytype struct
; out:
;   d0.l - boolean: check for removal? 

enemies_movement_none:
  clr.w      bob_anim_offset+2(a0)
  cmp.w      #64,enemy_framecounter(a0)
  bgt.s      .may_be_removed
  moveq.l    #0,d0
  rts
.may_be_removed:
  moveq.l    #1,d0
  rts

enemies_movement_flying_rotating:
  ; apply step
  move.l     enemy_move_next_step(a0),a2
  move.l     df_svgp_step_xpos_add(a2),d0
  move.l     df_svgp_step_ypos_add(a2),d1
  move.w     df_svgp_step_direction(a2),d2
  move.l     bob_bobtype_pointer(a0),a3
  move.w     bobtype_width_shift(a3),d3
  lsl.w      d3,d2
  add.l      d0,bob_xpos(a0)
  add.l      d1,bob_ypos(a0)
  move.w     d2,bob_anim_offset+2(a0)
  ; switch to next step (or stay at last step)
  lea.l      df_svgp_step_sizeof(a2),a2
  cmp.l      enemy_move_end_of_table(a0),a2
  beq.s      .move_loop_end_of_table
  move.l     a2,enemy_move_next_step(a0)
  ; return boolean "check for removal?"
  moveq.l    #0,d0                                                          ; enemy may NOT be removed
  rts
.move_loop_end_of_table:
  cmp.w      #8,enemy_framecounter(a0)                                      ; for very short tables (enemy shots) check for at least 8 frames on-screen
  bgt.s      .may_be_removed
  moveq.l    #0,d0
  rts
.may_be_removed:
  moveq.l    #1,d0                                                          ; enemy may     be removed
  rts

enemies_movement_flying_animloop:
  ; cycle through anim frames
  ; check delay (aka is new frame necessary?)
  lea.l      enemy_var_block(a0),a3
  move.l     enemy_enemytype_pointer(a0),a2
  move.b     enemy_mo_flyal_switch_counter(a3),d0
  add.b      #1,d0
  cmp.b      enemytype_animloop_delay(a2),d0
  bge.s      .new_anim_frame
  move.b     d0,enemy_mo_flyal_switch_counter(a3)
  bra.s      .end_of_animloop
.new_anim_frame:
  ; new anim frame must be set
  clr.b      enemy_mo_flyal_switch_counter(a3)
  move.w     bob_anim_offset+2(a0),d0
  add.w      enemytype_animloop_add(a2),d0
  cmp.w      enemytype_animloop_end(a2),d0
  blt.s      .end_of_anim_not_reached
  moveq.l    #0,d0
.end_of_anim_not_reached:
  move.w     d0,bob_anim_offset+2(a0)
.end_of_animloop:

  ; apply step
  move.l     enemy_move_next_step(a0),a2
  move.l     df_svgp_step_xpos_add(a2),d0
  move.l     df_svgp_step_ypos_add(a2),d1
  add.l      d0,bob_xpos(a0)
  add.l      d1,bob_ypos(a0)
  ; switch to next step (or stay at last step)
  lea.l      df_svgp_step_sizeof(a2),a2
  cmp.l      enemy_move_end_of_table(a0),a2
  beq.s      .move_loop_end_of_table
  move.l     a2,enemy_move_next_step(a0)
  ; return boolean "check for removal?"
  moveq.l    #0,d0                                                          ; enemy may NOT be removed
  rts
.move_loop_end_of_table:
  cmp.w      #8,enemy_framecounter(a0)                                      ; for very short tables (enemy shots) check for at least 8 frames on-screen
  bgt.s      .may_be_removed
  moveq.l    #0,d0
  rts
.may_be_removed:
  moveq.l    #1,d0                                                          ; enemy may     be removed
  rts

  endif                                                                     ; ifnd ENEMIES_ASM
