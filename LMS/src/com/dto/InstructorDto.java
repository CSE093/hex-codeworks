package com.dto;

public record InstructorDto(
        int id,
        String name,
        String username,
        String email,
        String phone,
        double salary
) {
}