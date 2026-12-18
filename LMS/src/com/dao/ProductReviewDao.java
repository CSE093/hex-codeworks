package com.dao;

import com.dto.ProductReviewDto;

import java.util.List;

public interface ProductReviewDao {

    List<ProductReviewDto> getReviewsByProductId(int productId);
}