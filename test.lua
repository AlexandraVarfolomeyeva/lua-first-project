-- Тестовое задание Три в ряд

Crystal = {}
function Crystal:new(letter)
    local obj= {}
        obj.letter = letter

    function obj:getLetter()
        return self.letter 
    end

    setmetatable(obj, self)
    self.__index = self; return obj
end
field = {}
num_rows = 10
num_cols = 10

function initiate_crystal_color() 
  local random_index = math.random(1, 6)
  return string.sub("ABCDEF", random_index, random_index)
end

function init()
  for i = 1, num_rows do
      field[i] = {} 
      for j = 1, num_cols do
        local new_crystal
          repeat
            new_crystal = Crystal:new(initiate_crystal_color()) 
          until (not validate_has_match(i, j, new_crystal))
          field[i][j] = new_crystal
      end
  end
  if (not check_has_moves()) then
    init()
  end
end

function validate_has_match(x, y, crystal)
    return (x > 2 and field[x - 2][y].letter == field[x - 1][y].letter and field[x - 1][y].letter == crystal.letter) 
      or (y > 2 and field[x][y - 2].letter == field[x][y - 1].letter and field[x][y - 1].letter == crystal.letter)
end

function get_from_input(inputstr, index)
    local separator = " "
    local sep_start = index * 2 + 1
    local sep_end = string.find(inputstr, separator, sep_start)
    if (sep_end ~= nil) then
      return string.sub(inputstr, sep_start, sep_end - 1)
    else
      return string.sub(inputstr, sep_start)
    end
end

function wrong_input()
  print("Неверные входные данные")
end

function no_moves()
  print("Нет возможных ходов")
end

function end_game(s)
  return (s == "q")
end

function cant_move()
  print("Данное перемещение невозможно");
end

function process_input(s)

  if (get_from_input(s, 0) ~= "m") then 
    wrong_input()
    return;
  end
  
  local x = tonumber(get_from_input(s, 1))
  local y = tonumber(get_from_input(s, 2))

  if (x == nil or y == nil or x < 0 or x > (num_rows - 1) or y < 0 or y > (num_cols - 1)) then
    wrong_input()
  end
  
  local d = get_from_input(s, 3)
  local new_x = x
  local new_y = y
  
  if (d == "l" and y > 0) then
    new_y = y - 1
  else if (d == "r" and y < (num_cols - 2)) then
   new_y = y + 1
  else  if (d == "u" and x > 0) then
     new_x = x - 1
  else if (d == "d" and x < (num_rows - 2)) then
    new_x = x + 1
  else
    wrong_input()
  end end end end
  
  return (x + 1), (y + 1), (new_x + 1), (new_y + 1)
end

function get_new_action()
  return io.read()
end

function tick()
    local s = get_new_action()
    while (not end_game(s))
    do
      local x, y, new_x, new_y = process_input(s)
      if (check_can_move(x, y, new_x, new_y)) then
        move(x, y, new_x, new_y)
        if not check_has_moves() then
          mix()
        end
      else
        cant_move()
      end
      dump()
      s = get_new_action()
    end
end

function swap(from_x, from_y, to_x, to_y)
  local crystal_tmp = field[from_x][from_y]
  field[from_x][from_y] = field[to_x][to_y]
  field[to_x][to_y] = crystal_tmp
end


function move(from_x, from_y, to_x, to_y)
  swap(from_x, from_y, to_x, to_y)
  repeat
    dump()
    remove_all()
    dump()
    move_down()
    dump()
    generate_top()
  until (not has_matches())
end

function mix()
  init()
end

function remove_all()
  -- in rows
  for i = 1, num_rows do
    local current_crystal = field[i][1]
    local count = 0
    for j = 1, num_cols do
      if (field[i][j].letter == current_crystal.letter) then
        count = count + 1
      else 
        if (count > 2) then
          for k = j - count, j - 1 do
            field[i][k] = Crystal:new(" ")
          end
        end
      count = 1
      current_crystal = field[i][j]
      end
    end
  end
  -- in columns
  for j = 1, num_cols do
    local current_crystal = field[1][j]
    local count = 0
    for i = 1, num_rows do
      if (field[i][j].letter == current_crystal.letter) then
        count = count + 1
      else 
        if (count > 2) then
          for k = i - count, i - 1 do
            field[k][j] = Crystal:new(" ")
          end
        end
      count = 1
      current_crystal = field[i][j]
      end
    end
  end
end

function has_matches()

    -- in rows
  for i = 1, num_rows do
    local current_crystal = field[i][1]
    local count = 0
    for j = 1, num_cols do
      if (field[i][j].letter == current_crystal.letter) then
        count = count + 1
      else 
        if (count > 2) then
          return true
        end
      count = 1
      current_crystal = field[i][j]
      end
    end
  end
  -- in columns
  for j = 1, num_cols do
    local current_crystal = field[1][j]
    local count = 0
    for i = 1, num_rows do
      if (field[i][j].letter == current_crystal.letter) then
        count = count + 1
      else 
        if (count > 2) then
          return true
        end
      count = 1
      current_crystal = field[i][j]
      end
    end
  end
  return false
end

function move_down()
  for i = 1, num_rows do
      local obj = {}
      k = num_cols
      for j = num_cols, 1, -1  do
        if (field[i][j].letter ~= " ") then 
          obj[k] = field[i][j]
          k = k - 1
          end
      end
      while (k >= 1) do 
        obj[k] = Crystal:new(" ") 
        k = k - 1
      end
      field[i] = obj
  end
end

function generate_top()
    for j = 1, num_cols do   
      for i = 1, num_rows do
      if (field[i][j].letter == " ") then
        field[i][j] = Crystal:new(initiate_crystal_color()) 
      end
    end
  end
end

function check_can_move(from_x, from_y, to_x, to_y)
  local from_crystal = field[from_x][from_y]
  local to_crystal = field[to_x][to_y]
  
  local vertical_up_match = (from_x > 3 and field[from_x - 1][from_y].letter == to_crystal.letter and field[from_x - 2][from_y].letter == to_crystal.letter)
                                or (to_x > 3 and field[to_x - 1][to_y].letter == from_crystal.letter and field[to_x - 2][to_y].letter == from_crystal.letter)

  if (vertical_up_match) then
    return true
  end
  
  local vertical_down_match = (from_x < (num_rows - 2) and field[from_x + 1][from_y].letter == to_crystal.letter and field[from_x + 2][from_y].letter == to_crystal.letter)
                                or (to_x < (num_rows - 2) and field[to_x + 1][to_y].letter == from_crystal.letter and field[to_x + 2][to_y].letter == from_crystal.letter)
  if (vertical_down_match) then
    return true
  end
   
  local horisontal_left_match = (from_y > 3 and field[from_x][from_y - 1].letter == to_crystal.letter and field[from_x][from_y - 2].letter == to_crystal.letter)
                                or (to_y > 3 and field[to_x][to_y - 1].letter == from_crystal.letter and field[to_x][to_y - 2].letter == from_crystal.letter)

  if (horisontal_left_match) then
    return true
  end
   
  local horisontal_right_match = (from_y < (num_rows - 2) and field[from_x][from_y + 1].letter == to_crystal.letter and field[from_x][from_y + 2].letter == to_crystal.letter)
                                or (to_y < (num_rows - 2) and field[to_x][to_y + 1].letter == from_crystal.letter and field[to_x][to_y + 2].letter == from_crystal.letter)
  if (horisontal_right_match) then
    return true
  end 
  
  return false
end

function check_has_moves()
  -- in rows
  for i = 1, num_rows do
    local current_crystal = field[i][1]
    local count = 0
    for j = 1, num_cols - 1 do
      if (field[i][j].letter == current_crystal.letter) then
        count = count + 1
      else 
        if (count >= 2 and field[i][j + 1].letter == current_crystal.letter) then
              return true
            end
        end
      end
      count = 1
      current_crystal = field[i][j]
    end
  -- in columns
  for j = 1, num_cols do
    local current_crystal = field[1][j]
    local count = 0
    for i = 1, num_rows - 1 do
      if (field[i][j].letter == current_crystal.letter) then
        count = count + 1
      else 
         if (count >= 2 and field[i + 1][j].letter == current_crystal.letter) then
              return true
          end
      end
      count = 1
      current_crystal = field[i][j]
      end
  end
  no_moves()
  return false
end

function dump()
  local str_column = '__'
  local str_highlight = '__'
    for j = 1, num_rows do
      str_column = str_column .. " " .. (j - 1)
      str_highlight = str_highlight .. " _"
    end
  print(str_column)
  print(str_highlight)
  for i = 1, num_cols do
  local str = (i - 1) .. "|"
    for j = 1, num_cols do
        str = str .. " " .. field[j][i].letter
    end
    print(str)
  end
end

init()
dump()
tick()

