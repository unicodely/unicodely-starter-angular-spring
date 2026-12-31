package com.example.app.security;

import com.example.app.TestcontainersConfiguration;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.test.web.servlet.MockMvc;

import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.user;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.cookie;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/** The public addresses are covered by HealthControllerTest, which calls them without signing in. */
@SpringBootTest
@AutoConfigureMockMvc
@Import(TestcontainersConfiguration.class)
class SecurityConfigTest {

	@Autowired
	MockMvc mvc;

	@Test
	void anyOtherAddressNeedsSignIn() throws Exception {
		mvc.perform(get("/api/not-listed")).andExpect(status().isUnauthorized());
		mvc.perform(get("/actuator/env")).andExpect(status().isUnauthorized());
	}

	@Test
	void signedInUserGetsThrough() throws Exception {
		mvc.perform(get("/api/not-listed").with(user("anna"))).andExpect(status().isNotFound());
	}

	@Test
	void publicAddressIsPublicForReadingOnly() throws Exception {
		mvc.perform(post("/api/health")).andExpect(status().isForbidden());
	}

	@Test
	void angularGetsTheCsrfCookie() throws Exception {
		mvc.perform(get("/api/health")).andExpect(cookie().httpOnly("XSRF-TOKEN", false));
	}

}
