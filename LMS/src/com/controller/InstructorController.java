
package com.controller;

import com.dao.InstructorDao;
import com.dao.impl.InstructorDaoImpl;
import com.dto.CourseDto;

import java.util.List;
import java.util.Scanner;

public class InstructorController {

    private InstructorDao instructorDao = new InstructorDaoImpl();

    public void process(String username, Scanner sc) {

        while (true) {

            System.out.println("\n---------- INSTRUCTOR DASHBOARD ----------");
            System.out.println("1. Show My Courses");
            System.out.println("2. Edit My Profile");
            System.out.println("0. Logout");
            System.out.println("------------------------------------------");

            int choice;

            try {
                choice = Integer.parseInt(sc.nextLine());
            } catch (NumberFormatException e) {
                System.out.println("Invalid input, try again.");
                continue;
            }

            switch (choice) {

                case 1 -> showMyCourses(username);

                case 2 -> editMyProfile(username, sc);

                case 0 -> {
                    System.out.println("Instructor logged out.");
                    return;
                }

                default -> System.out.println("Invalid input, try again.");
            }
        }
    }

    // Display instructor's courses
    private void showMyCourses(String username) {

        try {
            List<CourseDto> courses =
                    instructorDao.getInstructorCourses(username);

            System.out.println("\n---------- MY COURSES ----------");

            if (courses.isEmpty()) {
                System.out.println("No courses assigned to you.");
                return;
            }

            courses.forEach(System.out::println);

        } catch (RuntimeException e) {
            System.out.println(e.getMessage());
        }
    }

    // Update instructor email and contact number
    private void editMyProfile(String username, Scanner sc) {

        while (true) {

            System.out.println("\n---------- EDIT MY PROFILE ----------");
            System.out.println("1. Update Email");
            System.out.println("2. Update Contact Number");
            System.out.println("0. Back");
            System.out.println("-------------------------------------");

            int choice;

            try {
                choice = Integer.parseInt(sc.nextLine());
            } catch (NumberFormatException e) {
                System.out.println("Invalid input, try again.");
                continue;
            }

            switch (choice) {

                case 1 -> {
                    System.out.println("Enter new email:");
                    String email = sc.nextLine().trim();

                    if (email.isEmpty()) {
                        System.out.println("Email cannot be empty.");
                        break;
                    }

                    try {
                        instructorDao.updateInstructorProfile(
                                username, "email", email);
                    } catch (RuntimeException e) {
                        System.out.println(e.getMessage());
                    }
                }

                case 2 -> {
                    System.out.println("Enter new contact number:");
                    String phone = sc.nextLine().trim();

                    if (phone.isEmpty()) {
                        System.out.println("Contact number cannot be empty.");
                        break;
                    }

                    try {
                        instructorDao.updateInstructorProfile(
                                username, "contact", phone);
                    } catch (RuntimeException e) {
                        System.out.println(e.getMessage());
                    }
                }

                case 0 -> {
                    return;
                }

                default -> System.out.println("Invalid input, try again.");
            }
        }
    }
}
