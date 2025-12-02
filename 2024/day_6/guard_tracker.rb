position = [nil, nil]

def load_file
  File.read("suit_factory_map.txt").split("\n")
end

file = load_file

rows = file.map do |file_row|
  file_row.chars.map do |file_char|
    if file_char == "#"
      true
    elsif file_char == "^"
      position = 
      false
  end
end

move_instructions = [[1, 0],[0,1],[-1, 0],[0, -1]]
turn_counter = 0


