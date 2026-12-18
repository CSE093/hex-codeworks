
package com.repository;

import com.dto.CourseDto;
import com.utility.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class LearnerRepository {

    public List<CourseDto> getEnrolledCourses(String username) {

        List<CourseDto> list = new ArrayList<>();

        String sql = """
                SELECT c.id AS course_id,
                       c.name AS course_name,
                       c.fee,
                       i.name AS instructor_name,
                       d.name AS department_name
                FROM learner l
                JOIN user u ON u.id = l.user_id
                JOIN learner_course lc ON lc.learner_id = l.id
                JOIN course c ON c.id = lc.course_id
                JOIN instructor i ON i.id = c.instructor_id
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
                    "Could not retrieve enrolled courses.", e);
        }

        return list;
    }

    // CALL ENROLL PROCEDURE
    public void enrollInCourse(String username, int courseId) {

        String learnerIdSql = """
                SELECT l.id
                FROM learner l
                JOIN user u ON u.id = l.user_id
                WHERE u.username = ?
                """;

        String courseFeeSql = """
                SELECT fee
                FROM course
                WHERE id = ?
                """;

        try (Connection con = DBConnection.dbConnect()) {

            int learnerId;
            double amountPaid;

            // Get learner ID
            try (PreparedStatement ps =
                         con.prepareStatement(learnerIdSql)) {

                ps.setString(1, username);

                try (ResultSet rs = ps.executeQuery()) {

                    if (!rs.next()) {
                        throw new SQLException("Learner account not found.");
                    }

                    learnerId = rs.getInt("id");
                }
            }

            // Get course fee
            try (PreparedStatement ps =
                         con.prepareStatement(courseFeeSql)) {

                ps.setInt(1, courseId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (!rs.next()) {
                        throw new SQLException("Course not found.");
                    }

                    amountPaid = rs.getDouble("fee");
                }
            }

            // Call stored procedure with four parameters
            try (CallableStatement call =
                         con.prepareCall("{CALL enroll(?, ?, ?, ?)}")) {

                call.setInt(1, learnerId);
                call.setInt(2, courseId);
                call.setDouble(3, amountPaid);
                call.setNull(4, Types.VARCHAR);

                call.execute();
            }

            System.out.println("Course enrollment successful.");

        } catch (SQLException e) {
            throw new RuntimeException(
                    "Course enrollment failed: " + e.getMessage(), e);
        }
    }

    // Update learner profile using one common UPDATE query
    public void updateLearnerProfile(
            String username,
            String field,
            String value) {

        field = field.toLowerCase();

        if (!field.equals("name")
                && !field.equals("phone")
                && !field.equals("email")) {
            throw new IllegalArgumentException("Invalid profile field.");
        }

        String findSql = """
                SELECT l.id, l.contact_id
                FROM learner l
                JOIN user u ON u.id = l.user_id
                WHERE u.username = ?
                FOR UPDATE
                """;

        String insertSql = """
                INSERT INTO contact(primary_contact, main_email)
                VALUES (?, ?)
                """;

        String linkSql = """
                UPDATE learner
                SET contact_id = ?
                WHERE id = ?
                """;

        // Common UPDATE query for name, phone and email
        String updateSql = """
                UPDATE learner l
                JOIN user u ON u.id = l.user_id
                LEFT JOIN contact c ON c.id = l.contact_id
                SET
                    l.name = CASE
                        WHEN ? = 'name' THEN ?
                        ELSE l.name
                    END,
                    c.primary_contact = CASE
                        WHEN ? = 'phone' THEN ?
                        ELSE c.primary_contact
                    END,
                    c.main_email = CASE
                        WHEN ? = 'email' THEN ?
                        ELSE c.main_email
                    END
                WHERE u.username = ?
                """;

        try (Connection con = DBConnection.dbConnect()) {

            con.setAutoCommit(false);

            try {

                int learnerId;
                int contactId;

                // Get learner and contact IDs
                try (PreparedStatement ps = con.prepareStatement(findSql)) {

                    ps.setString(1, username);

                    try (ResultSet rs = ps.executeQuery()) {

                        if (!rs.next()) {
                            throw new SQLException("Learner profile not found.");
                        }

                        learnerId = rs.getInt("id");
                        contactId = rs.getInt("contact_id");

                        if (rs.wasNull()) {
                            contactId = 0;
                        }
                    }
                }

                // Create contact if it does not exist
                if (contactId == 0 && !field.equals("name")) {

                    try (PreparedStatement ps = con.prepareStatement(
                            insertSql, Statement.RETURN_GENERATED_KEYS)) {

                        ps.setString(1, "Not Provided");
                        ps.setString(2, "Not Provided");

                        ps.executeUpdate();

                        try (ResultSet keys = ps.getGeneratedKeys()) {

                            if (!keys.next()) {
                                throw new SQLException(
                                        "Could not create contact.");
                            }

                            contactId = keys.getInt(1);
                        }
                    }

                    // Link new contact to learner
                    try (PreparedStatement ps =
                                 con.prepareStatement(linkSql)) {

                        ps.setInt(1, contactId);
                        ps.setInt(2, learnerId);

                        ps.executeUpdate();
                    }
                }

                // Execute the common UPDATE query
                try (PreparedStatement ps =
                             con.prepareStatement(updateSql)) {

                    ps.setString(1, field);
                    ps.setString(2, value);

                    ps.setString(3, field);
                    ps.setString(4, value);

                    ps.setString(5, field);
                    ps.setString(6, value);

                    ps.setString(7, username);

                    int rows = ps.executeUpdate();

                    if (rows == 0) {
                        throw new SQLException("Learner profile was not updated.");
                    }
                }

                con.commit();

            } catch (SQLException e) {

                con.rollback();
                throw e;
            }

        } catch (SQLException e) {

            throw new RuntimeException(
                    "Could not update learner profile: " + e.getMessage(), e);
        }
    }
}
