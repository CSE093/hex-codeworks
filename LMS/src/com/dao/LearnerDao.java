
package com.dao;

import com.dto.CourseDto;
import com.dto.CourseInstructorStatDto;

import java.util.List;
import java.util.Map;

public interface LearnerDao {

    List<CourseDto> getEnrolledCourses(String username);

    List<CourseDto> getAvailableCourses();

    void enrollInCourse(String username, int courseId);

    Map<String, List<CourseDto>> viewCoursesByInstructorV1();

    List<CourseInstructorStatDto> viewCoursesByInstructorV2();

    // Common method to update learner profile
    void updateLearnerProfile(String username, String field, String value);
}
