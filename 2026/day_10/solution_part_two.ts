import { groupEnd } from 'node:console';
import fs from 'node:fs/promises';

const toIndex = (point: number[], grid: string[]) => {
    const divisor = Math.max(grid.at(0)!.length,grid.length);
    return point.at(0)! * divisor + point.at(1)!;
}

const toSetIndex = (points: number[][], grid: string[]) =>
    points.toSorted((p,q) => toIndex(p,grid) - toIndex(q,grid)).map(p => p.toString()).join("|");

const fromSetIndex = (index: string) =>
    index.split("|").map(s => s.split(",").map(s => parseInt(s)));

const isShelter = (points: number[][], destinations: number[][]) => 
    points.every(point => destinations.some(d => point.at(0)! == d.at(0)! && point.at(1)! == d.at(1)!));

const manhattan = (points: number[][], destinations: number[][]) =>
    Math.max(
        ...points.map(point => Math.min(...destinations.map(d => Math.abs(point.at(0)! - d.at(0)!) + Math.abs(point.at(1)!- d.at(1)!))))
    );

const isValidPoint= (point: number[], grid: string[]): boolean => 
    (point.at(0)! >= 0 && point.at(1)! >= 0 && point.at(0)! < grid!.at(0)!.length &&  point.at(1)!< grid.length);


const isValidSet= (points: number[][], grid: string[]): boolean => 
    new Set(points.map(p => toIndex(p,grid))).size === points.length;

const around = (points: number[][], grid: string[]): number[][][] => {
    const above = points.map(point => {
        const moved = [point.at(0)!, point.at(1)! - 1];
        return (isValidPoint(moved, grid) && grid.at(moved.at(1)!)?.at(moved.at(0)!) !== "#") ? moved : point;
    });
    const below = points.map(point => {
        const moved = [point.at(0)!, point.at(1)! + 1];
        return (isValidPoint(moved, grid) && grid.at(moved.at(1)!)?.at(moved.at(0)!) !== "#") ? moved : point;
    });
    const left = points.map(point => {
        const moved = [point.at(0)! - 1, point.at(1)!];
        return (isValidPoint(moved, grid) && grid.at(moved.at(1)!)?.at(moved.at(0)!) !== "#") ? moved : point;
    });
    const right = points.map(point => {
        const moved = [point.at(0)! + 1, point.at(1)!];
        return (isValidPoint(moved, grid) && grid.at(moved.at(1)!)?.at(moved.at(0)!) !== "#") ? moved : point;
    });

    return [above,below,left,right].filter(set => isValidSet(set, grid));
}

const aStar = (starts: number[][], ends: number[][], grid: string[]) => {
    const mStart = manhattan(starts, ends);
    let min = mStart;

    const candidates = { [mStart] : [{
        g: 0,
        h: mStart,
        node: starts
    }]};
    const minG = {
        [toSetIndex(starts,grid)]: 0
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
            const found = minG[toSetIndex(an,grid)];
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
            minG[toSetIndex(an,grid)] = g;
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

    return aStar(botPositions, shelterPositions, grid);
});

console.log(distances.reduce((acc: number, d: number) => acc * d, 1));
