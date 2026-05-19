canvas_handler:
  type: world
  debug: false
  events:
    on player right clicks block with:blank_canvas:
      - determine passively cancelled
    on player left clicks block:
      - ratelimit <player> 1t
      - define is_splash true
      - inject canvas_trace_task
    on player damages item_frame|glow_item_frame:
      - if <context.entity.framed_item.has_flag[canvas].not||true>:
        - stop
      - define item <player.item_in_hand||null>
      - if <[item].material.name.advanced_matches[<script[canvas_input_data].data_key[data].keys>].not||true>:
        - stop
      - define framed_item <context.entity.framed_item||null>
      - if <[framed_item].has_flag[canvas]||false> && <[item].material.name.advanced_matches[<script[canvas_input_data].data_key[data].keys>]||false>:
        - determine passively cancelled
        - define is_splash true
        - inject canvas_trace_task

    on player right clicks block:
      - ratelimit <player> 1t
      - if <context.location||null> == null:
        - stop
      - define frames <context.location.center.proc[find_block_item_frames]>
      - define normal <player.eye_location.ray_trace[return=normal;range=5]||null>
      - define frame_data <[frames].filter[get[direction].equals[<[normal]>]].first||null>
      - define frame <[frame_data].get[entity]||null>
      - define item <player.item_in_hand||null>
      - if <[item].material.name.advanced_matches[<script[canvas_input_data].data_key[data].keys>].not||true>:
        - stop
      - define framed_item <[frame].framed_item||null>
      - if <[framed_item].has_flag[canvas]||false> && <[item].material.name.advanced_matches[<script[canvas_input_data].data_key[data].keys.include[glass_pane]>]||false>:
        - determine passively cancelled
        - inject canvas_trace_task
    on player right clicks item_frame|glow_item_frame:
      - if <context.entity.framed_item.has_flag[canvas].not||true> && <player.item_in_hand.script.name.equals[blank_canvas].not||true> && <player.item_in_hand.material.name.equals[glass_pane].not||true>:
        - stop
      - determine passively cancelled
      - ratelimit <player> 1t
      - inject canvas_trace_task

canvas_trace_task:
  type: task
  debug: false
  script:
    - define hit.location <player.eye_location.ray_trace[range=5]||null>
    - define hit.normal <player.eye_location.ray_trace[return=normal]||null>
    - define block <player.cursor_on[5]||null>
    - define angle <player.location.pitch.abs>

    - if <[hit].get[location]> == null || <[block]> == null:
      - stop

    - define frames <[block].proc[find_block_item_frames]>

    - define frame_data <[frames].filter[get[direction].equals[<[hit].get[normal]>]].first||null>
    - define frame <[frame_data].get[entity]||null>
    - if <[frame]> == null:
      - stop

    - define framed_item <[frame].framed_item||null>
    - if <[framed_item].has_flag[canvas].not||true>:
      - if <[framed_item].material.name.equals[air]> && <player.item_in_hand.script.name.equals[blank_canvas]||false>:
        - map new:world image:canvas_images/background.png x:0 y:0 save:map
        - define canvas_item <item[filled_map].with[map=<entry[map].created_map>]>
        - define canvas_item <[canvas_item].with_flag[canvas]>
        - adjust <[frame]> framed:<[canvas_item]>
        - take iteminhand
      - stop
    - define item <player.item_in_hand||null>
    - if <[item].material.name.equals[glass_pane]||false>:
      - adjust <[frame]> framed:<[frame].framed_item.with_flag[canvas:!].with[map_locked=true]>
      - playsound sound:ENTITY_VILLAGER_WORK_SHEPHERD pitch:2 <[block].center>
      - take iteminhand
      - stop
    - if <[item].material.name.advanced_matches[<script[canvas_input_data].data_key[data].keys>].not||true>:
      - stop

    - define map_id <[framed_item].map||null>
    - if <[map_id]> == null:
      - stop

    - define entity_location_map <[frame].location.proc[location_tag_to_map]>
    - if <[hit].get[normal].y.equals[0]>:
      - define y_axis <location[0,1,0]>
      - define x_axis <[hit].get[normal].rotate_around_y[1.571].round>
    - else if <[hit].get[normal].y.equals[1]>:
      - define y_axis <location[0,0,-1]>
      - define x_axis <location[1,0,0]>
    - else if <[hit].get[normal].y.equals[-1]>:
      - define y_axis <location[0,0,1]>
      - define x_axis <location[1,0,0]>


    - if <[x_axis].x> != 0:
      - if <[hit].get[location].x> < 0:
        - define raw <element[1].sub[<[hit].get[location].x.mod[1].abs>]>
      - else:
        - define raw <[hit].get[location].x.mod[1]>

      - if <[x_axis].x> == -1:
        - define x <element[1].sub[<[raw]>]>
      - else:
        - define x <[raw]>
    - else if <[x_axis].y> != 0:
      - if <[hit].get[location].y> < 0:
        - define raw <element[1].sub[<[hit].get[location].y.mod[1].abs>]>
      - else:
        - define raw <[hit].get[location].y.mod[1]>

      - if <[x_axis].y> == -1:
        - define x <element[1].sub[<[raw]>]>
      - else:
        - define x <[raw]>
    - else if <[x_axis].z> != 0:
      - if <[hit].get[location].z> < 0:
        - define raw <element[1].sub[<[hit].get[location].z.mod[1].abs>]>
      - else:
        - define raw <[hit].get[location].z.mod[1]>

      - if <[x_axis].z> == -1:
        - define x <element[1].sub[<[raw]>]>
      - else:
        - define x <[raw]>


    - if <[y_axis].x> != 0:
      - if <[hit].get[location].x> < 0:
        - define raw <element[1].sub[<[hit].get[location].x.mod[1].abs>]>
      - else:
        - define raw <[hit].get[location].x.mod[1]>

      - if <[y_axis].x> == 1:
        - define y <element[1].sub[<[raw]>]>
      - else:
        - define y <[raw]>
    - else if <[y_axis].y> != 0:
      - if <[hit].get[location].y> < 0:
        - define raw <element[1].sub[<[hit].get[location].y.mod[1].abs>]>
      - else:
        - define raw <[hit].get[location].y.mod[1]>

      - if <[y_axis].y> == 1:
        - define y <element[1].sub[<[raw]>]>
      - else:
        - define y <[raw]>
    - else if <[y_axis].z> != 0:
      - if <[hit].get[location].z> < 0:
        - define raw <element[1].sub[<[hit].get[location].z.mod[1].abs>]>
      - else:
        - define raw <[hit].get[location].z.mod[1]>

      - if <[y_axis].z> == 1:
        - define y <element[1].sub[<[raw]>]>
      - else:
        - define y <[raw]>

    - define input_data <script[canvas_input_data].data_key[data].deep_get[<[item].material.name>]>
    - define should_take false
    - choose <[input_data].deep_get[type]||null>:
      - case stamp:
        - define layout <script[canvas_stamps].data_key[data].deep_get[star.layout]>
        - foreach <[layout].parse[replace_text[<&sp>]]> as:row:
          - define add_y <[loop_index]>
          - foreach <[row].split[]> as:bool:
            - define add_x <[loop_index]>
            - if <[bool]> == 1:
              - map <[map_id]> dot:yellow radius:0.3 x:<[x].mul[128].add[<[add_x]>].sub[<[row].length.div[2].round>]> y:<[y].mul[128].add[<[add_y]>].sub[<[layout].size.div[2].round>]>
        - adjust <[block].center.find_players_within[5]> send_map:<[map_id]>
      - case caption:
        - define should_take true
        - define text:<[item].display||!>
        - define set '<element[abcdefghijklmnopqrstuvwxyz]><element[abcdefghijklmnopqrstuvwxyz].to_uppercase>_- 1234567890!@#$%^&*()|[].,/#="'
        - if <[text].matches_character_set[<[set]>].not||true>:
          - stop
        - map <[map_id]> text:<[text]> x:<[x].mul[128].sub[<[text].text_width.div[2].round>]> y:<[y].mul[128].sub[8]>
        - adjust <[block].center.find_players_within[5]> send_map:<[map_id]>
      - case erase:
        - define should_take false
        - if <[is_splash]||false>:
          - ratelimit <player> 10t
          - define size 10
          - define durability <player.item_in_hand.durability>
          - define durability:++
          - inventory adjust slot:hand durability:<[durability]>
          - playeffect effect:item_crack special_data:paper at:<[hit].get[location].add[<[hit].get[normal].mul[0.0825]>]> offset:0.01 quantity:5
          - playsound sound:entity_sheep_shear <[block].center> pitch:1
        - else:
          - ratelimit <player> 1t
          - define durability <player.item_in_hand.durability>
          - define durability:+:<util.random.int[0].to[1]>
          - inventory adjust slot:hand durability:<[durability]>
          - playsound sound:entity_sheep_shear <[block].center> pitch:2
          - playeffect effect:redstone special_data:0.3|white at:<[hit].get[location].add[<[hit].get[normal].mul[0.0825]>]> offset:0 quantity:1
          - if <player.is_sneaking||false>:
            - define size 0.5
          - else:
            - define size 1
        - map <[map_id]> dot:<color[0,0,0,0]> x:<[x].mul[128]> y:<[y].mul[128]> radius:<[size]>
        - adjust <[block].center.find_players_within[5]> send_map:<[map_id]>
        - if <[durability]> > 238:
            - take iteminhand
            - playsound <player> sound:ENTITY_ITEM_BREAK
      - case dot:
        - if <[is_splash]||false>:
          - define should_take true
        - else:
          - define should_take <util.random_chance[50]>
        - define color <[input_data].deep_get[color].parsed>
        - if <[is_splash]||false>:
          - define size 10
          - playeffect effect:block_crack special_data:<[item].material.name.replace_text[_dye]>_wool at:<[hit].get[location].add[<[hit].get[normal].mul[0.0825]>]> offset:0 quantity:15
          - playsound sound:entity_player_splash <[block].center> pitch:2
        - else:
          - playsound sound:ENTITY_PLAYER_ATTACK_WEAK <[block].center> pitch:2
          - playeffect effect:redstone special_data:0.3|<[color]> at:<[hit].get[location].add[<[hit].get[normal].mul[0.0825]>]> offset:0 quantity:1
          - if <player.is_sneaking||false>:
            - define size 0.5
          - else:
            - define size 1
        - map <[map_id]> dot:<[color]> x:<[x].mul[128]> y:<[y].mul[128]> radius:<[size]>
        - adjust <[block].center.find_players_within[5]> send_map:<[map_id]>
    - if <[should_take]> && <player.gamemode.equals[creative].not||true>:
      - take iteminhand

find_block_item_frames:
  type: procedure
  debug: false
  definitions: location
  script:
    - definemap direction_map:
        1: <location[1,0,0]>
        2: <location[-1,0,0]>
        3: <location[0,0,1]>
        4: <location[0,0,-1]>
        5: <location[0,1,0]>
        6: <location[0,-1,0]>
    - define directions <[direction_map].values>
    - define entities <list>
    - foreach <[directions]> as:direction:
      - define entity_center <[location].center.add[<[direction].mul[0.53125]>]>
      - define entity <[entity_center].find_entities[item_frame|glow_item_frame].within[0.001].first||null>
      - if <[entity]> == null:
        - foreach next
      - definemap entity_data:
          direction: <[direction]>
          entity: <[entity]>
      - define entities:->:<[entity_data]>
    - determine <[entities]>

location_tag_to_map:
  type: procedure
  debug: false
  definitions: input
  script:
    - if <[input].as[location]||null> == null:
      - debug error "<&c>Wrong location tag as an input!"
      - determine null
    - define output.x <[input].x>
    - define output.y <[input].y>
    - define output.z <[input].z>
    - determine <[output]>

canvas_input_data:
  type: data
  debug: false
  data:
    white_dye:
      type: dot
      color: <color[#FFFFFF]>
    orange_dye:
      type: dot
      color: <color[#FF9300]>
    magenta_dye:
      type: dot
      color: <color[#B250D5]>
    light_blue_dye:
      type: dot
      color: <color[#29B6F6]>
    yellow_dye:
      type: dot
      color: <color[#FBFF00]>
    lime_dye:
      type: dot
      color: <color[#04FF00]>
    pink_dye:
      type: dot
      color: <color[#FF78FF]>
    gray_dye:
      type: dot
      color: <color[#707070]>
    light_gray_dye:
      type: dot
      color: <color[#B9B9B9]>
    cyan_dye:
      type: dot
      color: <color[#00B3B9]>
    purple_dye:
      type: dot
      color: <color[#883FD5]>
    blue_dye:
      type: dot
      color: <color[#3137FD]>
    brown_dye:
      type: dot
      color: <color[#723614]>
    green_dye:
      type: dot
      color: <color[#009D25]>
    red_dye:
      type: dot
      color: <color[#D52828]>
    black_dye:
      type: dot
      color: <color[#000000]>
    shears:
      type: erase
    name_tag:
      type: caption
    flint:
      type: stamp

blank_canvas:
  type: item
  material: map
  debug: false
  display name: <&r>Пустой холст
  recipes:
    1:
      type: shaped
      input:
      - honeycomb|rabbit_hide|honeycomb
      - rabbit_hide|map|rabbit_hide
      - honeycomb|rabbit_hide|honeycomb

canvas_fixer_handler:
  type: world
  debug: false
  events:
    on player clicks item in inventory:
      - if <context.slot.equals[3]||false>:
        - if <context.clicked_inventory.id_holder.equals[cartography]||false>:
          - if <context.clicked_inventory.list_contents.filter[has_flag[canvas]].size.is_more_than[0]||false>:
            - determine passively cancelled
    on player drags item in inventory:
      - if <context.slots.contains[3]||false>:
        - if <context.clicked_inventory.id_holder.equals[cartography]||false>:
          - if <context.clicked_inventory.list_contents.filter[has_flag[canvas]].size.is_more_than[0]||false>:
            - determine passively cancelled

canvas_stamps:
  type: data
  debug: false
  data:
    star:
      layout:
        - 1 0 1 1 0 0 0 1 1 1 0 1 1 0 1 0 1 0 1 1
        - 1 0 1 1 0 0 0 1 1 1 0 1 1 0 1 0 1 0 1 1
        - 1 0 1 1 0 0 0 1 1 1 0 1 1 0 1 0 1 0 1 1
        - 1 0 1 1 0 0 0 1 1 1 0 1 1 0 1 0 1 0 1 1
        - 1 0 1 1 0 0 0 1 1 1 0 1 1 0 1 0 1 0 1 1
        - 1 0 1 1 0 0 0 1 1 1 0 1 1 0 1 0 1 0 1 1