package com.dao;

import com.dto.CourseDto;
import com.dto.InstructorDto;
import com.dto.LearnerDto;
import com.model.Instructor;

import java.util.List;

public interface AdminDao {

    List<CourseDto> getCourseInfo();

    List<LearnerDto> getLearnerInfo();

    List<InstructorDto> getInstructorInfo();

    void onboardInstructor(Instructor instructor);

    List<CourseDto> getCourseInfoByDepartment();

    List<CourseDto> getCourseInfoWithSorting();

    void deleteLearner(int learnerId);
}