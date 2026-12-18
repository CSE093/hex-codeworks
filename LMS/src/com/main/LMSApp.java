package com.main;

import com.controller.AuthController;
import com.controller.ProductReviewController;

import java.util.Scanner;

public class LMSApp {

    public static void main(String[] args) {

        Scanner sc = new Scanner(System.in);

        AuthController authController = new AuthController(sc);

        ProductReviewController productReviewController =
                new ProductReviewController(sc);

        while (true) {

            authController.displayMenu();

            System.out.print("Choose: ");

            String input = sc.nextLine().trim();

            switch (input) {

                case "1" -> authController.login();

                case "2" -> {
                    authController.signUp();
                    System.out.println("SignUp success, please login.");
                }

                case "3" -> productReviewController.process();

                case "0" -> {
                    System.out.println("Exiting LMS.");
                    return;
                }

                default -> System.out.println("Invalid input, try again.");
            }
        }
    }
}