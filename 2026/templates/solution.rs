use std::io::{self, IsTerminal, Read};

const EXAMPLE: &str = "\
SMALL
INPUT
GOES
HERE
";

fn main() {
    let mut stdin = String::new();
    if !io::stdin().is_terminal() {
        io::stdin().read_to_string(&mut stdin).unwrap();
    }
    let raw = if stdin.trim().is_empty() { EXAMPLE } else { &stdin };
    let input: Vec<&str> = raw.lines().collect();

    let result = input;

    println!("{result:#?}");
}
