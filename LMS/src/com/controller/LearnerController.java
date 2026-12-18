
package com.controller;

import com.dao.LearnerDao;
import com.dao.impl.LearnerDaoImpl;
import com.dto.CourseDto;
import com.dto.CourseInstructorStatDto;

import java.util.List;
import java.util.Map;
import java.util.Scanner;

public class LearnerController {

    Scanner sc = new Scanner(System.in);
    LearnerDao learnerDao = new LearnerDaoImpl();

    public void process(String username) {

        while (true) {

            System.out.println("--------------Learner Dashboard-----------");
            System.out.println("1 to see all enrolled courses");
            System.out.println("2 to enroll in a course");
            System.out.println("3. View Courses by Instructor");
            System.out.println("4. View Courses & Instructor Stat");
            System.out.println("5. Update My Profile");
            System.out.println("0. Exit");
            System.out.println("------------------------------------------");

            int input;

            try {
                input = Integer.parseInt(sc.nextLine());
            } catch (NumberFormatException e) {
                System.out.println("Invalid input.");
                continue;
            }

            if (input == 0) {
                break;
            }

            switch (input) {

                case 1 -> {

                    List<CourseDto> courses =
                            learnerDao.getEnrolledCourses(username);

                    if (courses.isEmpty()) {
                        System.out.println("You have not enrolled in any courses.");
                    } else {
                        courses.forEach(System.out::println);
                    }
                }

                case 2 -> {

                    List<CourseDto> courses =
                            learnerDao.getAvailableCourses();

                    if (courses.isEmpty()) {
                        System.out.println("No courses available.");
                        break;
                    }

                    courses.forEach(System.out::println);

                    System.out.println("Enter course ID to enroll:");

                    int courseId = Integer.parseInt(sc.nextLine());

                    learnerDao.enrollInCourse(username, courseId);

                    System.out.println("Enrollment request completed.");
                }

                case 3 -> {

                    Map<String, List<CourseDto>> map =
                            learnerDao.viewCoursesByInstructorV1();

                    for (String key : map.keySet()) {

                        System.out.println("Instructor: " + key.toUpperCase());

                        List<CourseDto> list = map.get(key);

                        list.forEach(System.out::println);
                    }
                }

                case 4 -> {

                    List<CourseInstructorStatDto> listDto =
                            learnerDao.viewCoursesByInstructorV2();

                    listDto.forEach(System.out::println);
                }

                case 5 -> updateMyProfile(username);

                default -> System.out.println("Invalid input.");
            }
        }
    }

    // Update learner profile
    private void updateMyProfile(String username) {

        while (true) {

            System.out.println("---------- UPDATE MY PROFILE ----------");
            System.out.println("1. Update Name");
            System.out.println("2. Update Phone Number");
            System.out.println("3. Update Email");
            System.out.println("0. Back");

            int choice;

            try {
                choice = Integer.parseInt(sc.nextLine());
            } catch (NumberFormatException e) {
                System.out.println("Invalid input.");
                continue;
            }

            if (choice == 0) {
                break;
            }

            String field;

            switch (choice) {

                case 1 -> {
                    field = "name";
                    System.out.println("Enter new name:");
                }

                case 2 -> {
                    field = "phone";
                    System.out.println("Enter new phone number:");
                }

                case 3 -> {
                    field = "email";
                    System.out.println("Enter new email:");
                }

                default -> {
                    System.out.println("Invalid choice.");
                    continue;
                }
            }

            String value = sc.nextLine().trim();

            if (value.isEmpty()) {
                System.out.println("Value cannot be empty.");
                continue;
            }

            try {
                learnerDao.updateLearnerProfile(username, field, value);
                System.out.println("Profile updated successfully.");
            } catch (RuntimeException e) {
                System.out.println(e.getMessage());
            }
        }
    }
}
