package main

import (
	"log"
	"net/http"
	"os"

	"github.com/gin-gonic/gin"
)

func getenv(key, fallback string) string {
	if v := os.Getenv(key); v != "" {
		return v
	}
	return fallback
}

func newRouter() *gin.Engine {
	env := getenv("APP_ENV", "dev")
	if env != "dev" {
		gin.SetMode(gin.ReleaseMode)
	}
	r := gin.New()
	r.Use(gin.Logger(), gin.Recovery())
	r.GET("/health", func(c *gin.Context) {
		c.JSON(http.StatusOK, gin.H{"ok": true, "env": env})
	})
	r.GET("/", func(c *gin.Context) {
		c.JSON(http.StatusOK, gin.H{"service": "__PROJECT__", "env": env})
	})
	return r
}

func main() {
	addr := "0.0.0.0:" + getenv("PORT", "8080")
	log.Fatal(newRouter().Run(addr))
}
