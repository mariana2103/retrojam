anims = {
  rebirth = {
    frames = {70, 72, 74 ,76 , 64},
    speed = 0.5
  },

  zombie_walk = {
    frames = {9,11},
    speed = 1
  }
}

timer = 0
min_frame = 5
max_frame = 10
frame = min_frame
function _update()
  timer += 1
  if timer % 10 == 0 then
    frame = (frame + 1) % max_frame   -- cycle through 4 frames
    frame = max(frame, min_frame)
  end
end

function _draw()
  cls()
  spr(frame, 60, 60)  -- shows sprite 1,2,3,4 as animation
end

function zombie_walking()

end
