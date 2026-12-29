                                     ifnd       ENEMIES_I
ENEMIES_I                   equ 1

                                     include    "src/ingame/bob.i"
                                     include    "src/ingame/collisions.i"
                                     include    "../common/src/system/datafiles.i"

EnemiesCount                equ 16                                                    ; max enemies

; corresponds to BobLayer*
EnemyLayerAir               equ 0
EnemyLayerGround            equ 1

EnemyMovementNone           equ 0
EnemyMovementFlyingRotating equ 1
EnemyMovementFlyingAnimloop equ 2

EnemyBulletDirections       equ 16

                                     rsreset
; defines enemy_var_block for EnemyMovementNone
enemy_mo_none_counter:               rs.b       1                                     ; framecounter, updated when movement subroutine is called
enemy_mo_none_dummy:                 rs.b       1                                     ; dummy
enemy_mo_none_sizeof:                rs.b       0                                     ; MUST match size of enemy_var_block

                                     rsreset
; defines enemy_var_block for EnemyMovementFlyingRotating
enemy_mo_flyro_dummy:                rs.b       2                                     ; dummy
enemy_mo_flyro_sizeof:               rs.b       0                                     ; MUST math size of enemy_var_block

                                     rsreset
; defines enemy_var_block for EnemyMovementFlyingAnimloop
enemy_mo_flyal_switch_counter:       rs.b       1                                     ; framecounter for delay to switch between anim frames
enemy_mo_flyal_dummy:                rs.b       1                                     ; dummy
enemy_mo_flyal_sizeof:               rs.b       0                                     ; MUST math size of enemy_var_block

                                     rsreset
enemytype_bobtype_id:                rs.l       1                                     ; ID of corresponding bobtype
enemytype_bobtype_pointer:           rs.l       1                                     ; pointer to corresponding bobtype
enemytype_bounding_box:              rs.b       coll_bounding_box_sizeof              ; bounding box of enemy (relative to screen position)
enemytype_hitpoints:                 rs.w       1                                     ; initial hitpoints
enemytype_score:                     rs.w       1                                     ; score that is earned when enemy of this type is destroyed
enemytype_bullettype_id:             rs.l       1                                     ; zero when enemytype is not a shooter; ID of bullettype otherwise
enemytype_bullettype_pointer:        rs.l       1                                     ; zero when enemytype is not a shooter; pointer to corresponding bullettype otherwise
enemytype_shoot_initial_delay:       rs.w       1                                     ; zero when enemytype is not a shooter; delay for first shot otherwise 
enemytype_shoot_delay:               rs.w       1                                     ; zero when enemytype is not a shooter; delay between shots otherwise 
enemytype_layer:                     rs.b       1                                     ; layer of the enemytype, see EnemyLayer*
enemytype_collides_with_player:      rs.b       1                                     ; boolean - does collide with player (and kills player)
enemytype_collides_with_playershot:  rs.b       1                                     ; boolean - does collide with playershot (removes playershot and may suffer damage)
enemytype_destroyable:               rs.b       1                                     ; boolean - is destroyable (when suffering damage)
enemytype_movement:                  rs.b       1                                     ; movement of enemytype, see EnemyMovement*
enemytype_animloop_delay:            rs.b       1                                     ; if animloop, then frames of delay between two anim frames
enemytype_animloop_add:              rs.w       1                                     ; if animloop, then bytes to add for next anim frame
enemytype_animloop_end:              rs.w       1                                     ; if animloop, then byte-offset of end of animloop (means when reaching this offset, must reset to zero)
enemytype_sizeof:                    rs.b       0

                                     rsreset
enemy_bob_struct:                    rs.b       bob_sizeof                            ; embedded bob-struct
enemy_enemytype_pointer:             rs.l       1                                     ; pointer to enemytype-struct
enemy_move_next_step:                rs.l       1                                     ; when using svg path table - pointer to next step of movement table OR zero when there is no movement table
enemy_move_end_of_table:             rs.l       1                                     ; when using svg path table - pointer directly behind movement table
enemy_bounding_box:                  rs.b       coll_bounding_box_sizeof              ; bounding box of enemy (absolute screen position values, updated for every frame depending on current screen position)
enemy_hitpoints:                     rs.w       1                                     ; current hitpoints
enemy_framecounter:                  rs.w       1                                     ; incremented in every enemies_update call
enemy_shoot_delaycounter:            rs.w       1                                     ; current delay counter for spawning next bullet if enemy is a shooter
enemy_offset_shoot_delay:            rs.w       1                                     ; contains enemytype_shoot_initial_delay or enemytype_shoot_delay
enemy_var_block:                     rs.w       1                                     ; variable block ; may be used by movement subroutines, will be initialised with zero
enemy_sizeof:                        rs.b       0

                                     rsreset
enemybullet_spawn_struct:            rs.b       df_tld_enm_sizeof                     ; embedded span struct (filled and reused for spawning)
enemybullet_directions:              rs.l       EnemyBulletDirections                 ; pointers to movement tables create by svg path for all 16 directions
enemybullet_sizeof:                  rs.b       0
                                     endif                                            ; ifnd ENEMIES_I
