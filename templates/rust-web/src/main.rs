use std::env;
use std::io::{BufRead, BufReader, Write};
use std::net::{TcpListener, TcpStream};
use std::thread;

/// Body for a request path. Kept separate from the socket code so it is easy to test.
fn respond(path: &str, app_env: &str) -> String {
    if path == "/health" {
        format!("{{\"ok\":true,\"env\":\"{app_env}\"}}")
    } else {
        format!("{{\"service\":\"__PROJECT__\",\"env\":\"{app_env}\",\"path\":\"{path}\"}}")
    }
}

fn handle(mut stream: TcpStream, app_env: &str) -> std::io::Result<()> {
    let mut line = String::new();
    BufReader::new(&stream).read_line(&mut line)?;
    let path = line.split_whitespace().nth(1).unwrap_or("/");
    let body = respond(path, app_env);
    write!(
        stream,
        "HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{}",
        body.len(),
        body
    )
}

fn main() -> std::io::Result<()> {
    let app_env = env::var("APP_ENV").unwrap_or_else(|_| "dev".into());
    let port = env::var("PORT").unwrap_or_else(|_| "8080".into());
    let listener = TcpListener::bind(format!("0.0.0.0:{port}"))?;
    println!("listening on {port} ({app_env})");
    for stream in listener.incoming().flatten() {
        let app_env = app_env.clone();
        thread::spawn(move || {
            let _ = handle(stream, &app_env);
        });
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::respond;

    #[test]
    fn health_is_ok() {
        assert_eq!(respond("/health", "dev"), "{\"ok\":true,\"env\":\"dev\"}");
    }
}
