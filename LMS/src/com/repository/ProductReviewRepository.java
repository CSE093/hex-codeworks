package com.repository;

import com.dto.ProductReviewDto;
import com.utility.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class ProductReviewRepository {

    public List<ProductReviewDto> getReviewsByProductId(int productId) {

        List<ProductReviewDto> reviews = new ArrayList<>();

        String sql = """
                SELECT pr.id AS review_id,
                       pr.rating,
                       pr.review_text,
                       pr.product_id,
                       p.name AS product_name
                FROM product_review pr
                JOIN product p ON pr.product_id = p.id
                WHERE pr.product_id = ?
                """;

        try (Connection con = DBConnection.dbConnect();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, productId);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    ProductReviewDto dto = new ProductReviewDto(
                            rs.getLong("review_id"),
                            rs.getInt("rating"),
                            rs.getString("review_text"),
                            rs.getInt("product_id"),
                            rs.getString("product_name")
                    );

                    reviews.add(dto);
                }
            }

        } catch (Exception e) {

            throw new RuntimeException(
                    "Unable to fetch reviews: " + e.getMessage(), e);
        }

        return reviews;
    }
}