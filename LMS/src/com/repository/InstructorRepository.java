
package com.repository;

import com.dto.CourseDto;
import com.utility.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class InstructorRepository {

    // Display courses assigned to the logged-in instructor
    public List<CourseDto> getInstructorCourses(String username) {

        List<CourseDto> list = new ArrayList<>();

        String sql = """
                SELECT c.id AS course_id,
                       c.name AS course_name,
                       c.fee,
                       i.name AS instructor_name,
                       d.name AS department_name
                FROM instructor i
                JOIN user u ON u.id = i.user_id
                JOIN course c ON c.instructor_id = i.id
                JOIN department d ON d.id = c.department_id
                WHERE u.username = ?
                ORDER BY c.id
                """;

        try (Connection con = DBConnection.dbConnect();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, username);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    CourseDto dto = new CourseDto(
                            rs.getInt("course_id"),
                            rs.getString("course_name"),
                            rs.getDouble("fee"),
                            rs.getString("instructor_name"),
                            rs.getString("department_name")
                    );

                    list.add(dto);
                }
            }

        } catch (SQLException e) {
            throw new RuntimeException(
                    "Could not retrieve instructor courses.", e);
        }

        return list;
    }

    // Update instructor email or contact number
    public void updateInstructorProfile(
            String username, String field, String value) {

        String column;

        if (field.equalsIgnoreCase("email")) {
            column = "main_email";
        } else if (field.equalsIgnoreCase("contact")) {
            column = "primary_contact";
        } else {
            throw new IllegalArgumentException(
                    "Only email and contact number can be updated.");
        }

        String sql = """
                UPDATE contact c
                JOIN instructor i ON i.contact_id = c.id
                JOIN user u ON u.id = i.user_id
                SET c.%s = ?
                WHERE u.username = ?
                """.formatted(column);

        try (Connection con = DBConnection.dbConnect();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, value);
            ps.setString(2, username);

            int rows = ps.executeUpdate();

            if (rows == 0) {
                throw new SQLException(
                        "Instructor profile not found or not updated.");
            }

            System.out.println("Profile updated successfully.");

        } catch (SQLException e) {
            throw new RuntimeException(
                    "Could not update instructor profile: "
                            + e.getMessage(), e);
        }
    }
}
