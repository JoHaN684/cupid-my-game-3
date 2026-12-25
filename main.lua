local player
local orb
local enemigos
local tiempoizq
local vidas
local siguiente_enemigo
local gameover
local velocidad = 240
local mostrar_tiempo
local mostrar_texto
local mostrar_color

function love.load()
  love.window.setTitle("El enemigo es el Cronómetro")
  math.randomseed(os.time())
  resetGame()
end

function resetGame()
  local w = love.graphics.getWidth()
  local h = love.graphics.getHeight()

  player = {
    x = w / 2 - 15,
    y= h / 2 - 15,
    w = 30,
    h = 30,
    invuln = 0
  }

  orb = {
    x = 0,
    y = 0,
    size = 20
  }

  enemigos = {}
  tiempoizq = 15
  vidas = 0
  siguiente_enemigo = 10
  mostrar_tiempo = 0
  mostrar_texto = ""
  mostrar_color = {1, 1, 1}

  MovOrb()
  AparecerEnemigo()
  AparecerEnemigo()

end

function MovOrb()
  local margen = 40
  local maxX = love.graphics.getWidth() - margen - orb.size
  local maxY = love.graphics.getHeight() - margen - orb.size
  orb.x = math.random(margen, math.max(margen, maxX))
  orb.y = math.random(margen, math.max(margen, maxY))
end

function AparecerEnemigo()
  local w = love.graphics.getWidth()
  local h = love.graphics.getHeight()
  local size = 24
  local x, y

  repeat
    x = math.random(20, math.max(20, w-20-size))
    y = math.random(20, math.max(20, h-20-size))
  until math.abs(x - player.x) > 120 or math.abs(y - player.y) > 120

  local angulo = math.random() * math.pi * 2
  local spd = math.random(120, 120)
  table.insert(enemigos, {
      x = x,
      y = y,
      w = size,
      h = size,
      vx = math.cos(angulo) * spd,
      vy = math.sin(angulo) * spd
  })
end

function Colision(a, b)
  local bw = b.w or b.size
  local bh = b.h or b.size 
  return a.x < b.x + bw and 
        a.x + a.w > b.x and  
        a.y < b.y + bh and 
        a.y + a.h > b.y
end

function Mostrar(texto, color)
  mostrar_texto = texto
  mostrar_color = color
  mostrar_tiempo = 0.7
end

function love.update(dt)
  if gameover then
    if love.keyboard.isDown("r") then
      resetGame()
    end
    return
  end

  local w = love.graphics.getWidth()
  local h = love.graphics.getHeight()

  tiempoizq = tiempoizq- dt
  vidas = vidas + dt

  if tiempoizq <= 0 then
    tiempoizq = 0
    gameover = true
    return
  end

  if player.invuln > 0 then
    player.invuln = math.max(0, player.invuln - dt)
  end
  if mostrar_tiempo > 0 then
    mostrar_tiempo = math.max(0, player.invuln - dt)
  end
  if vidas >= siguiente_enemigo then
    AparecerEnemigo()
    siguiente_enemigo = siguiente_enemigo + 10
  end

  local dx, dy = 0, 0
  if love.keyboard.isDown("left", "a") then dx = dx - 1 end
  if love.keyboard.isDown("right", "d") then dx = dx + 1 end
  if love.keyboard.isDown("up", "w") then dy = dy - 1 end
  if love.keyboard.isDown("down", "s") then dy = dy + 1 end

  if dx ~= 0  and dy ~= 0 then
    local inv = 1 / math.sqrt(2)
    dx, dy = dx * inv, dy * inv
  end
  player.x = math.max(0, math.min(w - player.w, player.x + dx * velocidad * dt))
  player.y = math.max(0, math.min(h - player.h, player.y + dy * velocidad * dt))

  if Colision(player, orb) then
    tiempoizq = tiempoizq + 2
    Mostrar("+2", {0.3, 1, 0.4})
    MovOrb()
  end

  for _, e in ipairs(enemigos) do
    e.x = e.x + e.vx * dt
    e.y = e.y + e.vy * dt

    if e.x < 0 then
      e.x = 0
      e.vx = -e.vx
    elseif e.x + e.w > w then
      e.x = w - e.w
      e.vx = -e.vx
    end

    if e.y < 0 then
      e.y = 0
      e.vy = -e.vy
    elseif e.y + e.h > h then
      e.y = h - e.h
      e.vy = -e.vy
    end
    if player.invuln == 0 and Colision(player, e) then
      tiempoizq = math.max(0, tiempoizq - 3)
      player.invuln = 1.0
      Mostrar("-3s", {1, 0.3, 0.3})
      if tiempoizq <= 0 then
        gameover = true
        return
      end
    end
  end
end

function love.draw()
  local w = love.graphics.getWidth()
  local h = love.graphics.getHeight()

  love.graphics.clear(0.08, 0.09, 0.14)

  love.graphics.setColor(0.25, 0.95, 0.14)
  love.graphics.circle("fill", orb.x + orb.size / 2, orb.y + orb.size / 2, orb.size / 2)

  love.graphics.setColor(0.95, 0.25, 0.3)
  for _, e in ipairs(enemigos) do
    love.graphics.rectangle("fill", e.x, e.y, e.w, e.h, 4, 4)
  end

  local blink = player.invuln > 0 and math.floor(player.invuln * 12) % 2 == 0
  if not blink then
    love.graphics.setColor(0.3, 0.7, 1)
    love.graphics.rectangle("fill", player.x, player.y, player.w, player.h, 5, 5)
    love.graphics.setColor(1, 1, 1)
    love.graphics.rectangle("line", player.x, player.y, player.w, player.h, 5, 5)
  end
  if mostrar_tiempo > 0 then
    love.graphics.setColor(mostrar_color[1], mostrar_color[2], mostrar_color[3])
    love.graphics.printf(mostrar_texto, player.x-10, player.y-22, player.w+20, "center")
  end
  if tiempoizq < 5 then
    love.graphics.setColor(1, 0.3, 0.3)
  else
    love.graphics.setColor(1, 1, 1)
  end

  love.graphics.print(string.format("Tiempo: %.1fs", tiempoizq), 16, 16)

  love.graphics.setColor(0.85, 0.9, 1)
  love.graphics.print(string.format("Sobrevivido: %.1fs", vidas), 16, 36)
  love.graphics.print("Obstáculos: " .. #enemigos, 16, 56)

  if gameover then
    love.graphics.setColor(0, 0, 0, 0.72)
    love.graphics.rectangle("fill", 0, 0, w, h)

    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("¡Se acabó el tiempo!", 0, h / 2 - 40, w, "center")
    love.graphics.printf(string.format("Aguantaste %.1fs segundos", vidas), 0, h / 2 - 10, w, "center")
    love.graphics.printf("Pulsa R para reintentar", 0, h / 2 + 25, w, "center")
  end
end
