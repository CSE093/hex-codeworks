package com.controller;

import com.dao.AuthDao;
import com.dao.impl.AuthDaoImpl;
import com.enums.Role;
import com.exception.InvalidCredentialsException;
import com.model.Contact;
import com.model.Learner;
import com.model.User;

import java.util.Scanner;

public class AuthController {

    AuthDao authDao = new AuthDaoImpl();

    private Scanner sc;

    AdminController adminController = new AdminController();
    LearnerController learnerController = new LearnerController();
    InstructorController instructorController = new InstructorController();

    // Default constructor - preserves existing usage
    public AuthController() {
        this.sc = new Scanner(System.in);
    }

    // Constructor to share Scanner with LMSApp
    public AuthController(Scanner sc) {
        this.sc = sc;
    }

    public void displayMenu() {

        System.out.println("----------LOGIN------------");
        System.out.println("1 to Login");
        System.out.println("2 to SignUp");
        System.out.println("3 to View Product Ratings");
        System.out.println("0 to Exit");
        System.out.println("---------------------------");
    }

    public void login() {

        System.out.println("Username:");
        String username = sc.nextLine();

        System.out.println("Password:");
        String password = sc.nextLine();

        try {

            Role role = authDao.login(username, password);

            System.out.println("Welcome " + username);

            switch (role) {

                case LEARNER -> learnerController.process(username);

                case INSTRUCTOR ->
                        instructorController.process(username, sc);

                case ADMIN -> {

                    while (true) {

                        adminController.displayMenu();

                        int input;

                        try {
                            input = Integer.parseInt(sc.nextLine());
                        } catch (NumberFormatException e) {
                            System.out.println("Invalid input, try again.");
                            continue;
                        }

                        if (input == 0) {
                            break;
                        }

                        switch (input) {

                            case 1 -> adminController.instructorSignUp();

                            case 2 -> adminController.getCoursesInfo()
                                    .forEach(System.out::println);

                            case 3 -> adminController.getLearnerInfo()
                                    .forEach(System.out::println);

                            case 4 -> adminController.getInstructorInfo()
                                    .forEach(System.out::println);

                            case 5 -> adminController.getCourseInfoByDepartment()
                                    .forEach(System.out::println);

                            case 6 -> adminController.getCourseInfoWithSorting()
                                    .forEach(System.out::println);

                            case 7 -> adminController.deleteLearner();

                            default -> System.out.println(
                                    "Invalid input, try again.");
                        }
                    }
                }
            }

        } catch (InvalidCredentialsException e) {

            System.out.println(e.getMessage());
        }
    }

    public void signUp() {

        System.out.println("Enter name:");
        String name = sc.nextLine();

        System.out.println("Enter username:");
        String username = sc.nextLine();

        System.out.println("Enter password:");
        String password = sc.nextLine();

        System.out.println("Enter primary contact:");
        String phone = sc.nextLine();

        System.out.println("Enter main email:");
        String email = sc.nextLine();

        User user = new User(username, password, Role.LEARNER, true);

        Contact contact = new Contact();
        contact.setPrimaryContact(phone);
        contact.setPrimaryEmail(email);

        Learner learner = new Learner();
        learner.setName(name);
        learner.setUser(user);
        learner.setContact(contact);

        authDao.signUp(learner);
    }
}