import math

seed = "bvdhtkmq"
start_at = 1351
length = 16

pww = seed
step = 1

# Part 1
while len(pww) < start_at + length:
    chunk = pww[step-1:(2*step - 1)][::-1]
    pww += chunk
    step += 1

print("Part 1: " + pww[(start_at-1):(start_at+length - 1)])

# Part 2
base = seed
step = 1
start_at += 100000000000000
iterations = int(((math.sqrt(8*start_at + 1) - 1) // 2) + 1)
iterations_with_skips = 2*iterations
while len(base) < iterations_with_skips:
    chunk = base[step-1:(2*step - 1)][::-1]
    base += chunk
    step += 1

to_scan = base[(iterations-1):(2*iterations-1)][::-1]

offset = (iterations * (iterations - 1) / 2) + len(seed)
start_at = int(start_at - offset)
print("Part 2: " + to_scan[(start_at-1):(start_at+length - 1)])
