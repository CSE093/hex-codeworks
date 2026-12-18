
package com.dao;

import com.dto.CourseDto;

import java.util.List;

public interface InstructorDao {

    List<CourseDto> getInstructorCourses(String username);

    void updateInstructorProfile(String username, String field, String value);
}
