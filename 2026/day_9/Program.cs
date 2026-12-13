using System.Text;

var lines = (await File.ReadAllLinesAsync("input.txt")).Select(l => l.ToCharArray()).ToList();

// Part 1: Fill in the defined points
GridHelpers.FillConstrainedCells(lines);
GridHelpers.ShowPrintTime(lines);

// Part 2: Build a collection of all the existing networks
var unions = GridHelpers.BackfillUnions(lines);

var updates = 1;
var lastCheck = false;
while (updates > 0 || lastCheck)
{
    updates = 0;
    var closable = lastCheck ? 1 : 0;
    foreach (var blob in GridHelpers.FindBlobs(lines))
    {
        var newUnions = GridHelpers.BackfillUnions(lines);
        var (count, path) = GridHelpers.FillMissingUnions(blob, lines, newUnions, closable: closable);
        if (count == 1) { 
            lines = path!; 
            updates++; 
        }
    }

    if(lastCheck)
        break;

    if(updates == 0)
        lastCheck = true;
}

GridHelpers.ShowPrintTime(lines);


public static class GridHelpers
{
    public static List<char> GetOptions(int x, int y, List<char[]> grid)
    {
        var at = AtCoordinates(x, y, grid);

        if (at != '.')
        {
            return new List<char> { at };
        }

        var options = new List<char>();

        var above = Above(x, y, grid);
        var canConnectAbove = ReachesDown(Above(x, y, grid));
        var mustConnectAbove = canConnectAbove && above != '.';

        var below = Below(x, y, grid);
        var canConnectBelow = ReachesUp(below);
        var mustConnectBelow = canConnectBelow && below != '.';

        var left = Left(x, y, grid);
        var canConnectLeft = ReachesRight(left);
        var mustConnectLeft = canConnectLeft && left != '.';

        var right = Right(x, y, grid);
        var canConnectRight = ReachesLeft(right);
        var mustConnectRight = canConnectRight && right != '.';

        var musts = new[] { mustConnectAbove, mustConnectBelow, mustConnectLeft, mustConnectRight }.Count(m => m);
        if (musts > 2) 
            return [];

        if (mustConnectAbove && mustConnectBelow) return new List<char> { '|' };
        if (mustConnectAbove && mustConnectRight) return new List<char> { 'L' };
        if (mustConnectAbove && mustConnectLeft) return new List<char> { 'J' };
        if (mustConnectBelow && mustConnectLeft) return new List<char> { '7' };
        if (mustConnectBelow && mustConnectRight) return new List<char> { 'F' };
        if (mustConnectLeft && mustConnectRight) return new List<char> { '-' };

        if (mustConnectAbove && canConnectBelow) options.Add('|');
        if (mustConnectAbove && canConnectRight) options.Add('L');
        if (mustConnectAbove && canConnectLeft) options.Add('J');
        if (mustConnectBelow && canConnectLeft) options.Add('7');
        if (mustConnectBelow && canConnectRight) options.Add('F');
        if (mustConnectLeft && canConnectRight) options.Add('-');

        if (canConnectAbove && mustConnectBelow) options.Add('|');
        if (canConnectAbove && mustConnectRight) options.Add('L');
        if (canConnectAbove && mustConnectLeft) options.Add('J');
        if (canConnectBelow && mustConnectLeft) options.Add('7');
        if (canConnectBelow && mustConnectRight) options.Add('F');
        if (canConnectLeft && mustConnectRight) options.Add('-');

        if (options.Any()) return options.Distinct().ToList();

        if (canConnectAbove && canConnectBelow) options.Add('|');
        if (canConnectAbove && canConnectRight) options.Add('L');
        if (canConnectAbove && canConnectLeft) options.Add('J');
        if (canConnectBelow && canConnectLeft) options.Add('7');
        if (canConnectBelow && canConnectRight) options.Add('F');
        if (canConnectLeft && canConnectRight) options.Add('-');

        return options;
    }

    public static bool ReachesDown(char? symbol)
    {
        return symbol == 'F' || symbol == '7' || symbol == '|' || symbol == '.';
    }

    public static bool ReachesUp(char? symbol)
    {
        return symbol == '|' || symbol == 'L' || symbol == 'J' || symbol == '.';
    }

    public static bool ReachesRight(char? symbol)
    {
        return symbol == '-' || symbol == 'F' || symbol == 'L' || symbol == '.';
    }

    public static bool ReachesLeft(char? symbol)
    {
        return symbol == '-' || symbol == '7' || symbol == 'J' || symbol == '.';
    }

    public static char AtCoordinates(int x, int y, List<char[]> grid)
    {
        return grid[y][x];
    }

    public static char? Above(int x, int y, List<char[]> grid)
    {
        if (y == 0)
        {
            return null;
        }

        return AtCoordinates(x, y - 1, grid);
    }

    public static char? Below(int x, int y, List<char[]> grid)
    {
        if (y + 1 == grid.Count())
        {
            return null;
        }

        return AtCoordinates(x, y + 1, grid);
    }

    public static char? Left(int x, int y, List<char[]> grid)
    {
        if (x == 0)
        {
            return null;
        }

        return AtCoordinates(x - 1, y, grid);
    }

    public static char? Right(int x, int y, List<char[]> grid)
    {
        if (x + 1 == grid[0].Length)
        {
            return null;
        }

        return AtCoordinates(x + 1, y, grid);
    }

    public static void ShowPrintTime(List<char[]> lines)
    {
        long time = 0;
        var prices = new Dictionary<char, int>
        {
            { '|', 2 },
            { '-', 3 },
            { 'F', 5 },
            { '7', 7 },
            { 'L', 11},
            { 'J', 13},
            { '.', 0},
            { '#', 0},
        };

        for (int x = 0; x < lines.First().Length; x++)
        {
            for (int y = 0; y < lines.Count; y++)
            {
                var price = prices[GridHelpers.AtCoordinates(x, y, lines)];
                time += price * (1 + y + (1000 * x));
            }
        }

        Console.Write("The time is! ");
        Console.WriteLine(time);
    }

    public static void FillConstrainedCells(List<char[]> lines)
    {
        var changes = 1;
        while (changes > 0)
        {
            changes = 0;

            for (int x = 0; x < lines.First().Length; x++)
            {
                for (int y = 0; y < lines.Count; y++)
                {
                    var options = GridHelpers.GetOptions(x, y, lines);
                    if (options.Count == 1 && options.Single() != GridHelpers.AtCoordinates(x, y, lines))
                    {
                        changes++;

                        lines[y][x] = options.Single();
                    }
                }
            }
        }
    }

    public static int[] BackfillUnions(List<char[]> grid)
    {
        var unions = Enumerable.Range(0, grid.First().Length * grid.Count).ToArray();

        for (int x = 0; x < grid.First().Length; x++)
            {
                for (int y = 0; y < grid.Count; y++)
                {
                    FillUnion(x,y, grid, unions);
                }
            }

        return unions;
    }

    public static (int paths, List<char[]>? path) FillMissingUnions(List<(int x, int y)> blob, List<char[]> grid, int[] unions, int depth = 0, int closable = 0)
    {
        if(depth == blob.Count)
            return closable == 0 ? (1, grid) : (0, null);

        var (x, y) = blob[depth];
        var total = 0;
        List<char[]>? path = null;

        foreach (var opt in GetOptions(x,y,grid))
        {
            var tempGrid = grid.Select(row => (char[])row.Clone()).ToList();
            var tempUnions = (int[])unions.Clone();
            tempGrid[y][x] = opt;

            var newClosable = FillUnion(x,y, tempGrid, tempUnions) ? closable : closable - 1;
            if(newClosable < 0)
                continue;

            var (count, found) = FillMissingUnions(blob, tempGrid, tempUnions, depth + 1, newClosable);
            total += count;
            path = found ?? path;

            if (total > 1)
                break;
        }

        return(total, path);
    } 

    public static bool FillUnion(int x, int y, List<char[]> grid, int[] unions)
    {
        var at = AtCoordinates(x, y, grid);

        if (at == '.')
            return true;

        var above = Above(x, y, grid);
        var canConnectAbove = ReachesDown(Above(x, y, grid));
        var mustConnectAbove = canConnectAbove && above != '.';

        var below = Below(x, y, grid);
        var canConnectBelow = ReachesUp(below);
        var mustConnectBelow = canConnectBelow && below != '.';

        var left = Left(x, y, grid);
        var canConnectLeft = ReachesRight(left);
        var mustConnectLeft = canConnectLeft && left != '.';

        var right = Right(x, y, grid);
        var canConnectRight = ReachesLeft(right);
        var mustConnectRight = canConnectRight && right != '.';

        var valid = true;

        if (mustConnectAbove)
            valid &= unions.TryAddUnion(BuildIndex(x,y,grid), BuildIndex(x,y-1,grid));

        if (mustConnectBelow)
            valid &= unions.TryAddUnion(BuildIndex(x,y,grid), BuildIndex(x,y+1,grid));

        if (mustConnectLeft)
            valid &= unions.TryAddUnion(BuildIndex(x,y,grid), BuildIndex(x-1,y,grid));

        if (mustConnectRight) 
            valid &= unions.TryAddUnion(BuildIndex(x,y,grid), BuildIndex(x+1,y,grid));

        return valid;
    }

    public static int BuildIndex(int x, int y, List<char[]> grid)
    {
        return x * grid.Count + y;
    }

    public static int FindRoot(int toFind, int[] parents)
    {
        while (parents[toFind] != toFind)
        {
            toFind = parents[toFind];
        }
        return toFind;
    }

    public static bool TryAddUnion(this int[] parents, int first, int second)
    {
        var firstParent = FindRoot(first, parents);
        var secondParent = FindRoot(second, parents);

        if (firstParent == secondParent) 
            return false;

        parents[firstParent] = secondParent;
        return true;
    }

    public static List<List<(int x, int y)>> FindBlobs(List<char[]> grid)
    {
        var seen = new HashSet<(int, int)>();
        var blobs = new List<List<(int x, int y)>>();

        for (int y = 0; y < grid.Count; y++) {
            for (int x = 0; x < grid[0].Length; x++)
            {
                if (AtCoordinates(x,y, grid) != '.' || !seen.Add((x, y)))
                    continue;

                var blob = new List<(int x, int y)>();
                var stack = new Stack<(int x, int y)>([(x, y)]);
                while (stack.Count > 0)
                {
                    var (cx, cy) = stack.Pop();
                    blob.Add((cx, cy));
                    foreach (var (nx, ny) in new[] { (cx, cy - 1), (cx, cy + 1), (cx - 1, cy), (cx + 1, cy) })
                        if (ny >= 0 && ny < grid.Count && nx >= 0 && nx < grid[0].Length
                            && grid[ny][nx] == '.' && seen.Add((nx, ny)))
                            stack.Push((nx, ny));
                }
                blobs.Add(blob.OrderBy(c => c.y).ThenBy(c => c.x).ToList());
            }
        }
        return blobs;
    }
}