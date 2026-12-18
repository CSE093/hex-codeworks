
package com.dao.impl;

import com.dao.InstructorDao;
import com.dto.CourseDto;
import com.repository.InstructorRepository;

import java.util.List;

public class InstructorDaoImpl implements InstructorDao {

    private InstructorRepository instructorRepository;

    public InstructorDaoImpl() {
        this.instructorRepository = new InstructorRepository();
    }

    // Constructor for testing
    public InstructorDaoImpl(InstructorRepository instructorRepository) {
        this.instructorRepository = instructorRepository;
    }

    @Override
    public List<CourseDto> getInstructorCourses(String username) {
        return instructorRepository.getInstructorCourses(username);
    }

    @Override
    public void updateInstructorProfile(
            String username, String field, String value) {

        instructorRepository.updateInstructorProfile(
                username, field, value);
    }
}
