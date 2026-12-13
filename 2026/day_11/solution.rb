# Part 1!!!!
p eval("acc = 2026\n#{File.read('./input.txt')}") 

# Part 2
def shift_plus(range, by)
    bottom = range[0]
    top = range[1]

    unless bottom == :minf
        bottom += by
    end

    unless top == :inf
        top += by
    end

    [bottom, top]
end

def shift_minus(range, from)
    first = range[0]
    second = range[1]

    if first == :minf
        first = :inf
    else
        first = from - first
    end

    if second == :inf
        second = :minf
    else 
        second = from - second
    end

    [second,first]
end

def combine(ranges)
    boundaries = Set.new()
    ranges.each do |range|
      if range[0][0].is_a?(Integer)
        boundaries.add(range[0][0])
      end

      if range[0][1].is_a?(Integer)
        boundaries.add(range[0][1] + 1)
      end
    end
    boundaries = boundaries.to_a.sort

    boundaries = [:minf].concat(boundaries)
    new_ranges = boundaries.each_with_index.map do |boundary, index|
        second = index + 1 < boundaries.length ? boundaries[index + 1] -1 : :inf
        [boundary, second]
    end

    new_ranges.map do |new_range|
        overlaps = ranges.filter do |range|
            bottom = range[0][0] == :minf || (new_range[0] != :minf && range[0][0] <= new_range[0])
            top = range[0][1] == :inf || (new_range[1] != :inf  && range[0][1] >= new_range[1])

            bottom && top
        end

        [new_range, overlaps.map { |o| o[1] }.sum]
    end.filter { |nr| nr[1] > 0}
end

# Part 2
candidates = [[[:minf, :inf], 1]]
candidates = File.read('./input.txt').split("\n").reduce(candidates) do | acc, instruction |    
    instruction.sub!("acc = ","")
    operand = nil;
    op_value = 0;
    if instruction.start_with?("acc") 
        operand = :plus
        instruction.sub!("acc + ","")
        op_value = instruction.to_i
    else
        op_value = instruction.to_i
        operand = :minus
    end

    condition = nil
    than = 0
    if instruction.index('>')
        condition = :>
        than = instruction.slice(instruction.index('>') + 2, instruction.length).to_i
    end

    if instruction.index('<')
        condition = :<
        than = instruction.slice(instruction.index('<') + 2, instruction.length).to_i
    end


    (apply, passthrough) = acc.reduce([[],[]]) do |(apply, passthrough), candidate| 
        if condition == nil
            apply.append(candidate)
        elsif condition == :>
            if candidate[0][0] != :minf && candidate[0][0] > than
                apply.append(candidate)
            elsif  candidate[0][1] == :inf || candidate[0][1] > than
                apply.append([[than + 1,candidate[0][1]],candidate[1]])
                passthrough.append([[candidate[0][0],than],candidate[1]])
            else
                passthrough.append(candidate)
            end
        else
            if candidate[0][1] != :inf && candidate[0][1] < than
                apply.append(candidate)
            elsif candidate[0][0] == :minf || candidate[0][0] < than
                apply.append([[candidate[0][0], than - 1], candidate[1]])
                passthrough.append([[than, candidate[0][1]], candidate[1]])
            else
                passthrough.append(candidate)
            end
        end

        [apply, passthrough]
    end


    apply = apply.map do |val|
        if operand == :plus
            [shift_plus(val[0], op_value), val[1]]
        else
            [shift_minus(val[0], op_value), val[1]]
        end
    end

    combine(apply.concat(passthrough))
end

p candidates.filter { |c| c[0][0].is_a?(Integer) && c[0][0] <= 2026 && c[0][1].is_a?(Integer) && c[0][1] >= 2026 }.map { |c| c[1]}.sum
