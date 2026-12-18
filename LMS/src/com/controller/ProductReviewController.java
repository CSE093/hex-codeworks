package com.controller;

import com.dao.ProductReviewDao;
import com.dao.impl.ProductReviewDaoImpl;
import com.dto.ProductReviewDto;

import java.util.List;
import java.util.Scanner;

public class ProductReviewController {

    private Scanner sc;

    private ProductReviewDao productReviewDao;

    public ProductReviewController(Scanner sc) {

        this.sc = sc;

        this.productReviewDao = new ProductReviewDaoImpl();
    }

    public void process() {

        System.out.println("----Product Review-----");

        System.out.println("Enter Product Id:");

        try {

            int productId = Integer.parseInt(sc.nextLine().trim());

            List<ProductReviewDto> reviews =
                    productReviewDao.getReviewsByProductId(productId);

            if (reviews.isEmpty()) {

                System.out.println("No reviews found.");

                return;
            }

            for (ProductReviewDto review : reviews) {

                System.out.println(review);
            }

        } catch (NumberFormatException e) {

            System.out.println("Please enter a valid Product Id.");

        } catch (RuntimeException e) {

            System.out.println(e.getMessage());
        }
    }
}