use std::collections::HashMap;
use std::fs;
use std::time::Instant;
fn main() {
    let start = Instant::now();
    let file_path_input = "./inputs/input1.txt";
    let input = fs::read_to_string(file_path_input).unwrap();
    let file_path_presents = "./inputs/presents.txt";
    let presents_input = fs::read_to_string(file_path_presents).unwrap();
    
    let mut present_map: HashMap<u8, (Vec<Vec<u8>>, u8)> = HashMap::new();
    presents_input.split("\n\n").enumerate().for_each(|(i, s)| {
        let mut item_split = s.split(":");
        
        item_split.next();
        let mut sum = 0;
        let item = item_split.next().unwrap().trim().split("\n").map(|s| {
            let bytes = s.as_bytes().to_vec();
            for &byte in &bytes {
                if byte == b'#' {sum += 1;}
            }
            bytes
        }).collect::<Vec<Vec<u8>>>();
        present_map.insert(i as u8, (item, sum));
    });
    
    let problems: Vec<(u8, u8, Vec<u8>)> = input.split("\n").map(|s| {
        let mut size_elems = s.split(":");
        
        let mut size_split = size_elems.next().unwrap().split("x");
        let x = size_split.next().unwrap().parse::<u8>().unwrap();
        let y = size_split.next().unwrap().parse::<u8>().unwrap();
        
        let elems = size_elems.next().unwrap().trim().split(" ").map(|n| {
            n.parse::<u8>().unwrap()
        }).collect::<Vec<u8>>();

        (x, y, elems)
    }).collect();
    
    let mut sum = 0;
    for (x, y, presents) in problems {
        let size: u64 = x as u64 * y as u64;
        let sum_of_presents = presents.iter().enumerate().fold(0_u64, |acc, (i, &num)| {
            //let (_, size) = present_map.get(&(i as u8)).unwrap();
            acc + (num as u64)
        });
        if size > 8 * sum_of_presents { sum += 1}
    }
    
    let duration = start.elapsed();
    println!("Elapsed time: {:?}", duration);
    println!("The sum of presents is: {}", sum);
}
