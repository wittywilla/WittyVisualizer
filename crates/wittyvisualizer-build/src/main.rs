//! `wittyvisualizer-build` writes `dist/` from `src/`; `--check` only says whether it would change.
use std::path::PathBuf;

fn main() {
    let check = std::env::args().any(|a| a == "--check");
    let root = std::env::args().skip(1).find(|a| !a.starts_with("--")).map_or_else(|| PathBuf::from("."), PathBuf::from);
    let files = match wittyvisualizer_build::build::build(&root) {
        Ok(f) => f,
        Err(e) => {
            eprintln!("error: {e}");
            std::process::exit(1);
        }
    };
    let dist = root.join("dist");
    let mut stale = Vec::new();
    for (path, text) in &files {
        let at = dist.join(path);
        if std::fs::read_to_string(&at).ok().as_deref() != Some(text.as_str()) {
            stale.push(path.clone());
            if !check {
                if let Some(dir) = at.parent() {
                    std::fs::create_dir_all(dir).expect("create dist directory");
                }
                std::fs::write(&at, text).expect("write dist file");
            }
        }
    }
    // Files left behind by an effect that is gone.
    let norm = |p: &std::path::Path| p.to_string_lossy().replace('\\', "/");
    let known: std::collections::HashSet<String> = files.iter().map(|(p, _)| norm(&dist.join(p))).collect();
    let mut leftovers = Vec::new();
    collect(&dist, &mut leftovers);
    for f in leftovers.into_iter().filter(|f| !known.contains(&norm(f))) {
        stale.push(format!("{} (no longer built)", f.display()));
        if !check {
            std::fs::remove_file(&f).expect("remove old dist file");
        }
    }
    if check && !stale.is_empty() {
        eprintln!("dist/ is out of date; run `cargo run -p wittyvisualizer-build`:\n  {}", stale.join("\n  "));
        std::process::exit(1);
    }
    println!("{} files, {} changed", files.len(), stale.len());
}

fn collect(dir: &std::path::Path, out: &mut Vec<PathBuf>) {
    let Ok(rd) = std::fs::read_dir(dir) else { return };
    for e in rd.flatten() {
        let p = e.path();
        if p.is_dir() {
            collect(&p, out);
        } else {
            out.push(p);
        }
    }
}
