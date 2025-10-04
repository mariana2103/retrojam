frames = {70, 72, 74 ,76 , 64}
min_frame = 1
max_frame = 5.9
sprite = min_frame

function _update()
    if sprite < max_frame then
        sprite = sprite + .05

    else
        sprite = min_frame
    end
end

function _draw()
    cls()
    spr(frames[flr(sprite)], 60, 60,2,2)
end