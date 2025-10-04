anims = {
  idle = {
    frames = {64, 66},
    speed = 0.07
  },

  zombie_walk = {
    frames = {66,68},
    speed = 0.2
  },

  zombie_rebirth{
    frames = {70, 72, 74, 76, 64},
    speed = 0.1
  }
}

x = 60
y = 60
state = "idle"
anim_frame = 1
timer = 0
min_frame = 5
max_frame = 10
frame = min_frame
function _update()
    local moving = false
    local jumping = false

    if btn(0) then x -= 1 moving = true end -- left
    if btn(1) then x += 1 moving = true end -- right
    if btn(2) then jumping = true end -- up

    if moving then
      state = "zombie_walk"
    elseif jumping then 
      state = "zombie_rebirth"
    else
      state = "idle"
    end

    -- advance the animation frame
    local anim = anims[state]
    anim_frame += anim.speed
    if anim_frame > #anim.frames + 1 then
        anim_frame = 1
    end
end

function _draw()
    cls()

    local anim = anims[state]
    local frame_index = flr(anim_frame)
    local sprite_num = anim.frames[frame_index]

    spr(sprite_num, x, y, 2, 2)
end
