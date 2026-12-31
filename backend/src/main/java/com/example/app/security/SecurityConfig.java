package com.example.app.security;

import jakarta.servlet.DispatcherType;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.http.HttpStatus;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configurers.CsrfConfigurer;
import org.springframework.security.config.annotation.web.configurers.RequestCacheConfigurer;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.HttpStatusEntryPoint;

/**
 * Every address needs a signed-in user, except the ones listed here. A new endpoint is closed until someone opens it.
 * There is no way to sign in yet: the app adds the one chosen in docs/brief.md.
 */
@Configuration(proxyBeanMethods = false)
public class SecurityConfig {

	@Bean
	SecurityFilterChain securityFilterChain(HttpSecurity http) {
		return http
			.authorizeHttpRequests(requests -> requests
				// lets a public endpoint report its own error instead of 401
				.dispatcherTypeMatchers(DispatcherType.ERROR).permitAll()
				// public addresses: name the method and the exact path, no wildcards like /api/**
				.requestMatchers(HttpMethod.GET, "/api/health", "/actuator/health").permitAll()
				.anyRequest().authenticated())
			.exceptionHandling(errors -> errors
				.authenticationEntryPoint(new HttpStatusEntryPoint(HttpStatus.UNAUTHORIZED)))
			// XSRF-TOKEN cookie, which Angular's HttpClient sends back as a header on its own
			.csrf(CsrfConfigurer::spa)
			// do not open a session for every rejected request
			.requestCache(RequestCacheConfigurer::disable)
			.build();
	}

}
