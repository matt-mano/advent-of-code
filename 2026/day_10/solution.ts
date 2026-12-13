import { groupEnd } from 'node:console';
import fs from 'node:fs/promises';

const isShelter = (point: number[], destinations: number[][]) => 
    destinations.some(d => point.at(0)! == d.at(0)! && point.at(1)! == d.at(1)!);

const manhattan = (point: number[], destinations: number[][]) =>
    Math.min(...destinations.map(d => Math.abs(point.at(0)! - d.at(0)!) + Math.abs(point.at(1)!- d.at(1)!)));

const isValidPoint= (point: number[], grid: string[]): boolean => 
    (point.at(0)! >= 0 && point.at(1)! >= 0 && point.at(0)! < grid!.at(0)!.length &&  point.at(1)!< grid.length);

const around = (point: number[], grid: string[]): number[][] => {
    const x = point.at(0)!;
    const y = point.at(1)!;
    return [[x-1,y],[x+1,y],[x,y-1],[x,y+1]]
        .filter(c => isValidPoint(c,grid))
        .filter(c => grid.at(c.at(1)!)?.at(c.at(0)!) != "#")
}

const aStar = (start: number[], ends: number[][], grid: string[]) => {
    const mStart = manhattan(start, ends);
    let min = mStart;

    const divisor = Math.max(grid.at(0)!.length,grid.length);
    const toIndex = (point: number[]): number => point.at(0)! * divisor + point.at(1)!;
    const fromIndex = (index: number): number[] => [Math.floor(index / divisor), index % divisor];

    const candidates = { [mStart] : [{
        g: 0,
        h: mStart,
        node: start
    }]};
    const minG = {
        [toIndex(start)]: 0
    };

    while(true) {
        if ((candidates[min]?.length ?? 0) < 1) {
            min = Math.min(...(Object.keys(candidates).filter(k => (candidates[parseInt(k)]?.length ?? 0) > 0)).map(v => parseInt(v,10)));
        }

        const next = candidates[min]?.pop();
        if(!next) continue;
        if(isShelter(next.node,ends)){
            return next.g;
        }

        around(next.node,grid).forEach(an => {
            const found = minG[toIndex(an)];
            if(found != undefined && found <= next.g + 1) {
                return;
            }

            const g = next.g + 1;
            const h = manhattan(an, ends);
            const cost = g + h;

            if(candidates[cost] == undefined) candidates[cost] = [];
            candidates[cost].push({
                g: g,
                h: h,
                node: an
            });
            minG[toIndex(an)] = g;
        });
    }
}


const data = await fs.readFile('./input.txt', { encoding: 'utf8' });
const flatGrids = data.split('\n\n');
const grids = flatGrids.map(grid => grid.split('\n'));
const mini = [grids[0] as string[]];

const distances = grids.map(grid => {
    const botPositions = [];
    const shelterPositions: number[][] = [];

    for(let x = 0; x < (grid[0]?.length ?? 0); x++) {
        for(let y = 0; y < grid.length; y++) {
            const spot = grid[y]?.charAt(x);
            if(spot == "@") {
                botPositions.push([x,y]);
            } else if (spot =="S") {
                shelterPositions.push([x,y]);
            }
        }
    }

    return botPositions.map(bp => aStar(bp, shelterPositions, grid)).reduce((acc: number, d: number) => acc + d, 0);
});

console.log(distances.reduce((acc: number, d: number) => acc * d, 1));
