import sys

content = open(sys.argv[1], "r").readlines()
outfile = open(sys.argv[2], "wb")

# remove first line
content.pop(0)

for line in content:
    # remove newline character
    line = line.strip()
    multiplier = 1
    if('*' in line):
        multiplier = int(line.split('*')[0])
        value = int(line.split('*')[1], 16)
    else:
        value = int(line, 16)
    # convert hex to bytes
    print(f"Converting line: {line}")
    bytes_line = bytes([value] * multiplier)
    # write to output file
    outfile.write(bytes_line)

outfile.close()