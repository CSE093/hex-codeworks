package com.controller;

import com.dao.AdminDao;
import com.dao.impl.AdminDaoImpl;
import com.dto.CourseDto;
import com.dto.InstructorDto;
import com.dto.LearnerDto;
import com.enums.Role;
import com.model.Contact;
import com.model.Instructor;
import com.model.User;

import java.util.List;
import java.util.Scanner;

public class AdminController {

    Scanner sc = new Scanner(System.in);
    AdminDao adminDao = new AdminDaoImpl();

    public void displayMenu() {
        System.out.println("----------ADMIN------------");
        System.out.println("1 to onboard instructor");
        System.out.println("2 to view course info");
        System.out.println("3 to view learner info");
        System.out.println("4 to view instructor info");
        System.out.println("5 to view course info for specific department");
        System.out.println("6 to view course info with sorting options");
        System.out.println("7 to delete learner");
        System.out.println("0 to Exit");
        System.out.println("---------------------------");
    }

    public void instructorSignUp() {

        System.out.println("Enter instructor name:");
        String name = sc.nextLine();

        System.out.println("Enter username:");
        String username = sc.nextLine();

        System.out.println("Enter password:");
        String password = sc.nextLine();

        System.out.println("Enter salary:");
        double salary = Double.parseDouble(sc.nextLine());

        System.out.println("Enter primary contact:");
        String phone = sc.nextLine();

        System.out.println("Enter main email:");
        String email = sc.nextLine();

        User user = new User(username, password, Role.INSTRUCTOR, true);

        Contact contact = new Contact();
        contact.setPrimaryContact(phone);
        contact.setPrimaryEmail(email);

        Instructor instructor = new Instructor();
        instructor.setName(name);
        instructor.setSalary(salary);
        instructor.setUser(user);
        instructor.setContact(contact);

        adminDao.onboardInstructor(instructor);

        System.out.println("Instructor onboarded successfully.");
    }

    public List<CourseDto> getCoursesInfo() {
        return adminDao.getCourseInfo();
    }

    public List<LearnerDto> getLearnerInfo() {
        return adminDao.getLearnerInfo();
    }

    public List<InstructorDto> getInstructorInfo() {
        return adminDao.getInstructorInfo();
    }

    public List<CourseDto> getCourseInfoByDepartment() {
        return adminDao.getCourseInfoByDepartment();
    }

    public List<CourseDto> getCourseInfoWithSorting() {
        return adminDao.getCourseInfoWithSorting();
    }

    // Delete learner using learner ID
    public void deleteLearner() {

        List<LearnerDto> learners = adminDao.getLearnerInfo();

        if (learners.isEmpty()) {
            System.out.println("No learners available.");
            return;
        }

        System.out.println("---------- LEARNER LIST ----------");

        learners.forEach(learner ->
                System.out.println(
                        "ID: " + learner.id() +
                                " | Name: " + learner.name()
                )
        );

        System.out.println("Enter learner ID to delete:");

        int learnerId;

        try {
            learnerId = Integer.parseInt(sc.nextLine());
        } catch (NumberFormatException e) {
            System.out.println("Invalid learner ID.");
            return;
        }

        boolean exists = learners.stream()
                .anyMatch(learner -> learner.id() == learnerId);

        if (!exists) {
            System.out.println("Learner ID not found.");
            return;
        }

        System.out.println(
                "Are you sure you want to delete this learner? (yes/no)");

        String confirmation = sc.nextLine();

        if (!confirmation.equalsIgnoreCase("yes")) {
            System.out.println("Deletion cancelled.");
            return;
        }

        try {
            adminDao.deleteLearner(learnerId);
            System.out.println("Learner deleted successfully.");
        } catch (RuntimeException e) {
            System.out.println(e.getMessage());
        }
    }
}