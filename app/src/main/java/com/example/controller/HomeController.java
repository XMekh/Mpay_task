package com.example.controller;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;

@Controller
public class HomeController {

    @GetMapping("/")
    public String home(Model model) {
        model.addAttribute("message", "Welcome to mpay_task!");
        return "index";
    }

    @PostMapping("/greet")
    public String greet(@RequestParam String name, Model model) {
        if (name != null && !name.trim().isEmpty()) {
            model.addAttribute("greeting", "Hello, " + name + "! Nice to meet you!");
        } else {
            model.addAttribute("greeting", "Hello, Anonymous! Nice to meet you!");
        }
        return "index";
    }
} 