package com.repository;

import com.dto.CourseDto;
import com.dto.CourseInstructorStatDto;
import com.dto.InstructorDto;
import com.dto.LearnerDto;
import com.model.Contact;
import com.model.Instructor;
import com.model.User;
import com.utility.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class AdminRepository {

    public List<CourseDto> getCourseInfo() {

        List<CourseDto> list = new ArrayList<>();

        String sql = """
                SELECT c.id AS course_id,
                       c.name AS course_name,
                       c.fee,
                       i.name AS instructor_name,
                       d.name AS department_name
                FROM course c
                JOIN instructor i ON c.instructor_id = i.id
                JOIN department d ON c.department_id = d.id
                """;

        try (Connection con = DBConnection.dbConnect();
             PreparedStatement stmt = con.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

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

        } catch (SQLException e) {
            throw new RuntimeException(
                    "Could not fetch course information.", e);
        }

        return list;
    }

    public List<LearnerDto> getLearnerInfo() {

        List<LearnerDto> list = new ArrayList<>();

        String sql = """
                SELECT l.id,
                       l.name,
                       u.username,
                       c.main_email AS email,
                       COALESCE(a.city, 'Not Provided') AS city
                FROM learner l
                LEFT JOIN user u ON l.user_id = u.id
                LEFT JOIN contact c ON l.contact_id = c.id
                LEFT JOIN address a ON l.address_id = a.id
                """;

        try (Connection con = DBConnection.dbConnect();
             PreparedStatement stmt = con.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {

                LearnerDto dto = new LearnerDto(
                        rs.getInt("id"),
                        rs.getString("name"),
                        rs.getString("username"),
                        rs.getString("email"),
                        rs.getString("city")
                );

                list.add(dto);
            }

        } catch (SQLException e) {
            throw new RuntimeException(
                    "Could not fetch learner information.", e);
        }

        return list;
    }

    public List<InstructorDto> getInstructorInfo() {

        List<InstructorDto> list = new ArrayList<>();

        String sql = """
                SELECT i.id,
                       i.name,
                       u.username,
                       c.main_email AS email,
                       c.primary_contact AS phone,
                       i.salary
                FROM instructor i
                LEFT JOIN user u ON i.user_id = u.id
                LEFT JOIN contact c ON i.contact_id = c.id
                """;

        try (Connection con = DBConnection.dbConnect();
             PreparedStatement stmt = con.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {

                InstructorDto dto = new InstructorDto(
                        rs.getInt("id"),
                        rs.getString("name"),
                        rs.getString("username"),
                        rs.getString("email"),
                        rs.getString("phone"),
                        rs.getDouble("salary")
                );

                list.add(dto);
            }

        } catch (SQLException e) {
            throw new RuntimeException(
                    "Could not fetch instructor information.", e);
        }

        return list;
    }

    public void onboardInstructor(Instructor instructor) {

        String userSql =
                "INSERT INTO user(username, password, role, is_active) VALUES (?, ?, ?, ?)";

        String contactSql =
                "INSERT INTO contact(primary_contact, main_email) VALUES (?, ?)";

        String instructorSql =
                "INSERT INTO instructor(name, salary, user_id, contact_id) VALUES (?, ?, ?, ?)";

        try (Connection con = DBConnection.dbConnect()) {

            con.setAutoCommit(false);

            try {

                long userId;

                try (PreparedStatement ps = con.prepareStatement(
                        userSql, Statement.RETURN_GENERATED_KEYS)) {

                    User user = instructor.getUser();

                    ps.setString(1, user.getUsername());
                    ps.setString(2, user.getPassword());
                    ps.setString(3, user.getRole().name());
                    ps.setBoolean(4, user.isActive());

                    ps.executeUpdate();

                    userId = generatedId(ps);
                }

                long contactId;

                try (PreparedStatement ps = con.prepareStatement(
                        contactSql, Statement.RETURN_GENERATED_KEYS)) {

                    Contact contact = instructor.getContact();

                    ps.setString(1, contact.getPrimaryContact());
                    ps.setString(2, contact.getPrimaryEmail());

                    ps.executeUpdate();

                    contactId = generatedId(ps);
                }

                try (PreparedStatement ps =
                             con.prepareStatement(instructorSql)) {

                    ps.setString(1, instructor.getName());
                    ps.setDouble(2, instructor.getSalary());
                    ps.setLong(3, userId);
                    ps.setLong(4, contactId);

                    ps.executeUpdate();
                }

                con.commit();

            } catch (SQLException e) {

                con.rollback();
                throw e;
            }

        } catch (SQLException e) {
            throw new RuntimeException(
                    "Instructor onboarding failed.", e);
        }
    }

    public List<CourseInstructorStatDto> getCourseInstructorStat() {

        List<CourseInstructorStatDto> list = new ArrayList<>();

        String sql = """
                SELECT i.name,
                       COUNT(c.id) AS num_of_courses
                FROM course c
                JOIN instructor i ON c.instructor_id = i.id
                GROUP BY i.name
                """;

        try (Connection con = DBConnection.dbConnect();
             PreparedStatement stmt = con.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {

                CourseInstructorStatDto dto =
                        new CourseInstructorStatDto(
                                rs.getString("name"),
                                rs.getInt("num_of_courses")
                        );

                list.add(dto);
            }

        } catch (SQLException e) {
            throw new RuntimeException(
                    "Could not fetch instructor course statistics.", e);
        }

        return list;
    }

    // Delete learner and dependent records
    public void deleteLearner(int learnerId) {

        String findSql = """
                SELECT user_id
                FROM learner
                WHERE id = ?
                FOR UPDATE
                """;

        String deleteEnrollmentSql =
                "DELETE FROM learner_course WHERE learner_id = ?";

        String deleteReviewSql =
                "DELETE FROM review WHERE learner_id = ?";

        String deleteLearnerSql =
                "DELETE FROM learner WHERE id = ?";

        String checkInstructorSql =
                "SELECT COUNT(*) FROM instructor WHERE user_id = ?";

        String deactivateUserSql =
                "UPDATE user SET is_active = 0 WHERE id = ?";

        try (Connection con = DBConnection.dbConnect()) {

            con.setAutoCommit(false);

            try {

                int userId;

                // Find learner and linked user account
                try (PreparedStatement ps =
                             con.prepareStatement(findSql)) {

                    ps.setInt(1, learnerId);

                    try (ResultSet rs = ps.executeQuery()) {

                        if (!rs.next()) {
                            throw new SQLException("Learner ID not found.");
                        }

                        userId = rs.getInt("user_id");
                    }
                }

                // Delete learner's enrollments
                try (PreparedStatement ps =
                             con.prepareStatement(deleteEnrollmentSql)) {

                    ps.setInt(1, learnerId);
                    ps.executeUpdate();
                }

                // Delete learner's reviews
                try (PreparedStatement ps =
                             con.prepareStatement(deleteReviewSql)) {

                    ps.setInt(1, learnerId);
                    ps.executeUpdate();
                }

                // Delete learner record
                try (PreparedStatement ps =
                             con.prepareStatement(deleteLearnerSql)) {

                    ps.setInt(1, learnerId);

                    if (ps.executeUpdate() == 0) {
                        throw new SQLException("Learner deletion failed.");
                    }
                }

                // Deactivate the user only if it is not linked to an instructor
                boolean usedByInstructor;

                try (PreparedStatement ps =
                             con.prepareStatement(checkInstructorSql)) {

                    ps.setInt(1, userId);

                    try (ResultSet rs = ps.executeQuery()) {
                        rs.next();
                        usedByInstructor = rs.getInt(1) > 0;
                    }
                }

                if (!usedByInstructor) {

                    try (PreparedStatement ps =
                                 con.prepareStatement(deactivateUserSql)) {

                        ps.setInt(1, userId);
                        ps.executeUpdate();
                    }
                }

                con.commit();

            } catch (SQLException e) {

                con.rollback();
                throw e;
            }

        } catch (SQLException e) {
            throw new RuntimeException(
                    "Could not delete learner: " + e.getMessage(), e);
        }
    }

    private long generatedId(PreparedStatement ps) throws SQLException {

        try (ResultSet keys = ps.getGeneratedKeys()) {

            if (!keys.next()) {
                throw new SQLException(
                        "Database did not return a generated ID.");
            }

            return keys.getLong(1);
        }
    }
}