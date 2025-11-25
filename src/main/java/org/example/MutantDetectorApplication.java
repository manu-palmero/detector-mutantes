package org.example;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cache.annotation.EnableCaching;

/**
 * Aplicación principal de detección de mutantes optimizada.
 * Configurada para máximo rendimiento con caché habilitado.
 */
@SpringBootApplication
@EnableCaching
public class MutantDetectorApplication {
    
    public static void main(String[] args) {
        // Configuraciones JVM para optimización
        System.setProperty("spring.jpa.defer-datasource-initialization", "true");
        System.setProperty("spring.jpa.show-sql", "false");
        
        SpringApplication app = new SpringApplication(MutantDetectorApplication.class);
        
        // Configuraciones adicionales para rendimiento
        app.setLogStartupInfo(false);
        
        app.run(args);
    }
}
