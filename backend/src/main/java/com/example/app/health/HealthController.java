package com.example.app.health;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

/** Lets the frontend check that the API is reachable. Docker checks /actuator/health instead. */
@RestController
public class HealthController {

	public record Health(String status) {
	}

	@GetMapping("/api/health")
	public Health health() {
		return new Health("UP");
	}

}
