use axum::{routing::get, Json, Router};
use serde_json::{json, Value};
use std::env;

fn app_env() -> String {
    env::var("APP_ENV").unwrap_or_else(|_| "dev".into())
}

async fn health() -> Json<Value> {
    Json(json!({ "ok": true, "env": app_env() }))
}

async fn root() -> Json<Value> {
    Json(json!({ "service": "__PROJECT__", "env": app_env() }))
}

fn app() -> Router {
    Router::new().route("/", get(root)).route("/health", get(health))
}

#[tokio::main]
async fn main() {
    let port = env::var("PORT").unwrap_or_else(|_| "8080".into());
    let listener = tokio::net::TcpListener::bind(format!("0.0.0.0:{port}"))
        .await
        .expect("bind");
    println!("listening on {port} ({})", app_env());
    axum::serve(listener, app()).await.expect("serve");
}

#[cfg(test)]
mod tests {
    use super::*;

    #[tokio::test]
    async fn health_is_ok() {
        let Json(body) = health().await;
        assert_eq!(body["ok"], true);
    }
}
