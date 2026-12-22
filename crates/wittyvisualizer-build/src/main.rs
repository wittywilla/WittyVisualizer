//! `wittyvisualizer-build` writes `dist/` from `src/`; `--check` only says whether it would change,
//! and whether a file that `witty.json` or a `package.json` names is missing.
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
    let gone = missing(&root);
    if !gone.is_empty() {
        eprintln!("named, and not there:\n  {}", gone.join("\n  "));
        std::process::exit(1);
    }
    println!("{} files, {} changed", files.len(), stale.len());
}

/// What `witty.json` names that isn't there, and what a `package.json` names in `web/dist`, which
/// isn't kept in git, that has no source to be built from.
fn missing(root: &std::path::Path) -> Vec<String> {
    let read = |name: &str| -> serde_json::Value {
        std::fs::read_to_string(root.join(name)).ok().and_then(|s| serde_json::from_str(&s).ok()).unwrap_or_default()
    };
    let mut gone = Vec::new();
    let manifest = read("witty.json");
    if manifest.is_null() {
        return vec!["witty.json".into()];
    }
    let mut named = Vec::new();
    strings(&manifest["settings"], &mut named);
    strings(&manifest["description"], &mut named);
    strings(&manifest["extends"]["visualizer"], &mut named);
    for view in manifest["views"].as_object().into_iter().flatten().map(|(_, v)| v) {
        if let Some(folder) = view["root"].as_str() {
            named.push(format!("{folder}/index.html"));
        }
    }
    gone.extend(named.into_iter().filter(|p| !root.join(p).exists()).map(|p| format!("witty.json: {p}")));
    for (file, folder) in [("package.json", "web/"), ("web/package.json", "")] {
        let package = read(file);
        if package.is_null() {
            gone.push(file.into());
            continue;
        }
        let mut named = Vec::new();
        for key in ["main", "types", "exports"] {
            strings(&package[key], &mut named);
        }
        for p in named {
            let name = p.trim_start_matches("./").strip_prefix(folder).and_then(|p| p.strip_prefix("dist/"));
            let source = name.map(|n| n.trim_end_matches(".d.ts").trim_end_matches(".js"));
            if !source.is_some_and(|s| root.join(format!("web/src/{s}.ts")).is_file()) {
                gone.push(format!("{file}: {p}"));
            }
        }
    }
    gone
}

/// Every string in a value.
fn strings(v: &serde_json::Value, into: &mut Vec<String>) {
    match v {
        serde_json::Value::String(s) => into.push(s.clone()),
        serde_json::Value::Array(a) => a.iter().for_each(|v| strings(v, into)),
        serde_json::Value::Object(o) => o.values().for_each(|v| strings(v, into)),
        _ => {}
    }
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
