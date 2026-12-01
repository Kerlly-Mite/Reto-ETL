package main

import (
	"net/url"
	"os"
)

// Config agrupa la configuración del servidor. Todo viene de variables de entorno (.env),
// de modo que las credenciales nunca llegan al frontend.
type Config struct {
	Port       string
	DBHost     string
	DBPort     string
	DBName     string
	DBUser     string
	DBPassword string
	CORSOrigin string
}

func getenv(clave, porDefecto string) string {
	if v := os.Getenv(clave); v != "" {
		return v
	}
	return porDefecto
}

func LoadConfig() Config {
	return Config{
		Port:       getenv("API_PORT", "8081"),
		DBHost:     getenv("DB_HOST", "localhost"),
		DBPort:     getenv("DB_PORT", "5434"),
		DBName:     getenv("DB_NAME", "reto_etl"),
		DBUser:     getenv("DB_USER", "postgres"),
		DBPassword: getenv("DB_PASSWORD", ""),
		CORSOrigin: getenv("CORS_ORIGIN", "http://localhost:5173"),
	}
}

// DSN arma la cadena de conexión escapando correctamente usuario y contraseña.
func (c Config) DSN() string {
	u := url.URL{
		Scheme: "postgres",
		User:   url.UserPassword(c.DBUser, c.DBPassword),
		Host:   c.DBHost + ":" + c.DBPort,
		Path:   "/" + c.DBName,
	}
	return u.String()
}
