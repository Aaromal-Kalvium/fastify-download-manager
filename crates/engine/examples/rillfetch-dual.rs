use mdm_engine::{Options, Route, fetch, net};
use std::{env, path::Path};

#[tokio::main]
async fn main() -> Result<(), Box<dyn std::error::Error>> {
    let args: Vec<_> = env::args().skip(1).collect();
    let [url, path, primary, secondary] = args.as_slice() else {
        return Err("Usage: rillfetch-dual URL OUTPUT PRIMARY_ADAPTER SECONDARY_ADAPTER".into());
    };
    if primary.eq_ignore_ascii_case(secondary) {
        return Err("Choose two different adapters".into());
    }
    let adapters = net::adapters();
    let bound = |name: &str| match net::route_for(name, &adapters) {
        r @ Route::Bound(_) => Ok(r),
        _ => Err(format!("Adapter unavailable: {name}")),
    };
    let bytes = std::sync::Arc::new([
        std::sync::atomic::AtomicU64::new(0),
        std::sync::atomic::AtomicU64::new(0),
    ]);
    let opts = Options {
        route_bytes: Some(bytes.clone()),
        route: bound(primary)?,
        extra_routes: vec![bound(secondary)?],
        ..Options::default()
    };
    let url: url::Url = url.parse()?;
    if !matches!(url.scheme(), "http" | "https") {
        return Err("Expected an HTTP or HTTPS URL".into());
    }
    let result = fetch(url, Path::new(path), opts, |_, _| {}).await?;
    for (name, value) in [primary, secondary].iter().zip(bytes.iter()) {
        println!(
            "{name}: {} segmented bytes",
            value.load(std::sync::atomic::Ordering::Relaxed)
        );
    }
    println!("Finished {} bytes: {}", result.size, result.path.display());
    Ok(())
}
