frames = {32, 34, 36 ,38 , 9}
min_frame = 1
max_frame = 5.9
sprite = min_frame

function _update()
    if sprite < max_frame then
        sprite = sprite + .1

    else
        sprite = min_frame
    end
end

function _draw()
    cls()
    spr(frames[flr(sprite)], 60, 60,2,2)
end