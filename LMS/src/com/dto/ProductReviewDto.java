package com.dto;

public record ProductReviewDto(
        long reviewId,
        int rating,
        String reviewText,
        int productId,
        String productName
) {
}