package com.example.controller;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.test.web.servlet.MockMvc;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@WebMvcTest(HomeController.class)
class HomeControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Test
    void testHomePage() throws Exception {
        mockMvc.perform(get("/"))
                .andExpect(status().isOk())
                .andExpect(view().name("index"))
                .andExpect(model().attribute("message", "Welcome to mpay_task!"));
    }

    @Test
    void testGreetWithName() throws Exception {
        mockMvc.perform(post("/greet")
                .param("name", "John"))
                .andExpect(status().isOk())
                .andExpect(view().name("index"))
                .andExpect(model().attribute("greeting", "Hello, John! Nice to meet you!"));
    }

    @Test
    void testGreetWithEmptyName() throws Exception {
        mockMvc.perform(post("/greet")
                .param("name", ""))
                .andExpect(status().isOk())
                .andExpect(view().name("index"))
                .andExpect(model().attribute("greeting", "Hello, Anonymous! Nice to meet you!"));
    }

    @Test
    void testGreetWithNullName() throws Exception {
        mockMvc.perform(post("/greet"))
                .andExpect(status().isOk())
                .andExpect(view().name("index"))
                .andExpect(model().attribute("greeting", "Hello, Anonymous! Nice to meet you!"));
    }
} 