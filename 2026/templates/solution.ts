import { readFileSync } from 'node:fs'

const EXAMPLE = `
SMALL
INPUT
GOES
HERE
`

const stdin: string = process.stdin.isTTY ? '' : readFileSync(0, 'utf8')
const input: string[] = (stdin.trim() ? stdin : EXAMPLE).replace(/^\n/, '').replace(/\n$/, '').split('\n')

const result = input

console.log(result)
