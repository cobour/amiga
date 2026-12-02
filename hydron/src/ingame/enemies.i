                                     ifnd       ENEMIES_I
ENEMIES_I        equ 1

                                     include    "src/ingame/bob.i"
                                     include    "src/ingame/collisions.i"

EnemiesCount     equ 16                                                      ; max enemies

EnemyLayerAir    equ 0
EnemyLayerGround equ 1

                                     rsreset
enemytype_bobtype_id:                rs.l       1                            ; ID of corresponding bobtype
enemytype_bobtype_pointer:           rs.l       1                            ; pointer to corresponding bobtype
enemytype_bounding_box:              rs.b       coll_bounding_box_sizeof     ; bounding box of enemy (relative to screen position)
enemytype_hitpoints:                 rs.w       1                            ; initial hitpoints
enemytype_score:                     rs.w       1                            ; score that is earned when enemy of this type is destroyed
enemytype_layer:                     rs.b       1                            ; layer of the enemytype, see EnemyLayer*
enemytype_collides_with_player:      rs.b       1                            ; boolean - does collide with player (and kills player)
enemytype_collides_with_playershot:  rs.b       1                            ; boolean - does collide with playershot (removes playershot and may suffer damage)
enemytype_destroyable:               rs.b       1                            ; boolean - is destroyable (when suffering damage)
enemytype_sizeof:                    rs.b       0

                                     rsreset
enemy_bob_struct:                    rs.b       bob_sizeof                   ; embedded bob-struct
enemy_enemytype_pointer:             rs.l       1                            ; pointer to enemytype-struct
enemy_move_next_step:                rs.l       1                            ; pointer to next step of movement table OR zero when there is no movement table
enemy_move_end_of_table:             rs.l       1                            ; pointer directly behind movement table
enemy_bounding_box:                  rs.b       coll_bounding_box_sizeof     ; bounding box of enemy (absolute screen position values, updated for every frame depending on current screen position)
enemy_hitpoints:                     rs.w       1                            ; current hitpoints
enemy_sizeof:                        rs.b       0

                                     endif                                   ; ifnd ENEMIES_I
