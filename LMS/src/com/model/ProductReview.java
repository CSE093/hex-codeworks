package com.model;

public class ProductReview {

    private long id;
    private double rating;
    private String reviewText;
    private int productId;

    public ProductReview() {
    }

    public ProductReview(long id, double rating,
                         String reviewText, int productId) {

        this.id = id;
        this.rating = rating;
        this.reviewText = reviewText;
        this.productId = productId;
    }

    public long getId() {
        return id;
    }

    public void setId(long id) {
        this.id = id;
    }

    public double getRating() {
        return rating;
    }

    public void setRating(double rating) {
        this.rating = rating;
    }

    public String getReviewText() {
        return reviewText;
    }

    public void setReviewText(String reviewText) {
        this.reviewText = reviewText;
    }

    public int getProductId() {
        return productId;
    }

    public void setProductId(int productId) {
        this.productId = productId;
    }
}