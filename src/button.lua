    Button = {}
    Button.__index = Button

<<<<<<< HEAD
function Button:new(config)
    local obj = {
        states  ={177, 178},
        currentStateSpr = 177,
        isOn = true,
        posX = config.posX,
        posY = config.posY
    }
    setmetatable(obj, Button)
    return obj
end

function Button:onPressed()
    sfx(1)
    if self.isOn then
            self.currentStateSpr = self.states[2]
            self.isOn = false
        else
            self.currentStateSpr = self.states[1]
            self.isOn = true
        end
    
end
=======
    function Button:new(config)
        local obj = {
            states  ={177, 178},
            currentStateSpr = 177,
            isOn = true,
            posX = config.posX,
            posY = config.posY,
            portalX = config.portalX,
            portalBeginY = config.portalBeginY,
            column_size = config.column_size
        }
        setmetatable(obj, Button)
        return obj
    end

    function Button:onPressed()
        if self.isOn then
            self.currentStateSpr = self.states[2]
            fill_column_up(self.portalX, self.portalBeginY, self.column_size, 155)
            self.isOn = false
        else
            self.currentStateSpr = self.states[1]
            fill_column_up(self.portalX, self.portalBeginY,self.column_size, 130)
            self.isOn = true
        end
            
    end
>>>>>>> 8c8f2567adb8735544e8c847929f00f0f45eb25c



    function Button:draw()
        map(0, 0, 0, 0, 128, 128)
        spr(self.currentStateSpr, self.posX, self.posY)
    end


    function fill_column_up(x, start_y, height, tile_id)
    for i = 0, height - 1 do
        local y = start_y - i
        mset(x, y, tile_id)
    end

end