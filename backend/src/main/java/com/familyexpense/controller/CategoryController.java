package com.familyexpense.controller;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Arrays;
import java.util.List;

@RestController
@RequestMapping("/categories")
@CrossOrigin(origins = "*")
public class CategoryController {

    private static final List<String> CATEGORIES = Arrays.asList(
            "Еда",
            "Транспорт",
            "Покупки",
            "Здоровье",
            "Развлечения",
            "Коммунальные",
            "Образование",
            "Другое"
    );

    @GetMapping
    public ResponseEntity<List<String>> getCategories() {
        System.out.println("Get categories request");
        return ResponseEntity.ok(CATEGORIES);
    }
}