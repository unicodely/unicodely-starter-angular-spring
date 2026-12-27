package com.example.app;

import org.springframework.boot.SpringApplication;

/** Local dev without compose.dev.yml: runs the app against a throwaway Postgres container. */
public class TestApplication {

	public static void main(String[] args) {
		SpringApplication.from(Application::main).with(TestcontainersConfiguration.class).run(args);
	}

}
