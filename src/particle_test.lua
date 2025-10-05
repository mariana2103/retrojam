function _init()
    -- PARTICLES
    --blood_demo(34, 34,25, 0.9, 0.3 ) -- x, y, num particles, horizontal range, vertical force 
    cls()
    starfield_demo(100) -- size of field, goes from down to up
end

-- update runs every frame
function _update()
    -- PARTICLES
    update_psystems()
end

-- draw runs every frame
function _draw()
    cls()
    -- PARTICLES
    for ps in all(particle_systems) do
        draw_ps(ps)
    end
end