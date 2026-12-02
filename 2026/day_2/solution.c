#include <stdio.h>

int main()
{
    // INPUT FORMAT: Numbers only, delete the trailing cairrage return
    FILE *fp = fopen("input.txt", "r");

    char this_character;
    int last_character_mapping, this_character_mapping, distance, part_two_distance, found;

    last_character_mapping = 0;
    this_character_mapping = 0;
    distance = 0;
    part_two_distance = 0;
    found = 0;

    int frequencies[6] = { 0 };

    while ((this_character = fgetc(fp)) != EOF) {
        if (this_character == 'r') {
            this_character_mapping = 0;
            frequencies[0] += 1;
        } else if (this_character == 'o') {
            this_character_mapping = 1;
            frequencies[1] += 1;
        } else if (this_character == 'y') {
            this_character_mapping = 2;
            frequencies[2] += 1;
        } else if (this_character == 'g') {
            this_character_mapping = 3;
            frequencies[3] += 1;
        } else if (this_character == 'b') {
            this_character_mapping = 4;
            frequencies[4] += 1;
        } else {
            this_character_mapping = 5;
            frequencies[5] += 1;
        }

        distance += (this_character_mapping - last_character_mapping);
        if (this_character_mapping - last_character_mapping <= 0) {
            distance += 6;
        }

        last_character_mapping = this_character_mapping;
    }

    printf("Part 1 Distance is %d.", distance);
    fclose(fp);

    for (int i = 0; i < 6; i++)
    {
        if (frequencies[i] > 0) {
            found += 1;
        }
        part_two_distance += 6* frequencies[i];
    }

    // Individual transitions don't matter, we eventually get from 'r' to 'o'
    // ... at least in my input
    part_two_distance -= 5;

    printf(" The longest distance could be %d.\n\r", part_two_distance);
}