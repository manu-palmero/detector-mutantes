package org.example.config;

import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Info;
import io.swagger.v3.oas.models.info.License;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class SwaggerConfig {

    @Bean
    public OpenAPI mutantOpenAPI() {
        return new OpenAPI().info(new Info()
                .title("Mutant Detector API")
                .description("API para detección de ADN mutante y estadísticas.")
                .version("0.1")
                .license(new License().name("Uso educativo")));
    }
}
