use std::fs;

fn main() {
    // --snip--
    let file_path = "./inputs/SunRun2026.TXT";

    let contents = fs::read_to_string(file_path)
        .expect("Should have been able to read the file");
    
    let times: Vec<u64> = contents.trim().split("\n")
        .map(|line| {
            let data = line.trim().split_whitespace().nth(2).map(|time| {
                let mut split = time.split(":").collect::<Vec<&str>>().into_iter().rev();
                if split.len() <=1 { return 0; }
                let seconds = split.next().unwrap().parse::<u64>().expect(line);
                let minute_seconds = split.next().unwrap().parse::<u64>().expect(time) * 60;
                let hour_seconds = split.next().map(|hours| hours.parse::<u64>().expect(time) * 3600).unwrap_or(0);
                seconds + minute_seconds + hour_seconds
            }).unwrap_or(0);
            data
        })
        .filter(|&x| x != 0).collect();

    let len = times.len();
    println!("{times:#?}");
    let avg_seconds = times.iter().sum::<u64>() / len as u64;
    let avg_minutes = avg_seconds / 60;
    let rem_seconds = avg_seconds % 60;
    let avg_time = format!("{avg_minutes}:{rem_seconds:02}");
    println!("{avg_time}");
    println!("{avg_seconds}");
    let avg_pace = avg_seconds / 10;
    let avg_pace_minutes = avg_pace / 60;
    let avg_pace_seconds = avg_pace % 60;
    let avg_pace_time = format!("{avg_pace_minutes}:{avg_pace_seconds:02}");
    println!("{avg_pace_time}");
}
