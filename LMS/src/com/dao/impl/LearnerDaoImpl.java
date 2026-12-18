
package com.dao.impl;

import com.dao.LearnerDao;
import com.dto.CourseDto;
import com.dto.CourseInstructorStatDto;
import com.repository.AdminRepository;
import com.repository.LearnerRepository;

import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

public class LearnerDaoImpl implements LearnerDao {

    private AdminRepository adminRepository;
    private LearnerRepository learnerRepository;

    // Default constructor for LMS application
    public LearnerDaoImpl() {
        this.adminRepository = new AdminRepository();
        this.learnerRepository = new LearnerRepository();
    }

    // Constructor for Mockito testing
    public LearnerDaoImpl(
            AdminRepository adminRepository,
            LearnerRepository learnerRepository) {

        this.adminRepository = adminRepository;
        this.learnerRepository = learnerRepository;
    }

    @Override
    public List<CourseDto> getEnrolledCourses(String username) {
        return learnerRepository.getEnrolledCourses(username);
    }

    @Override
    public List<CourseDto> getAvailableCourses() {
        return adminRepository.getCourseInfo();
    }

    @Override
    public void enrollInCourse(String username, int courseId) {
        learnerRepository.enrollInCourse(username, courseId);
    }

    @Override
    public Map<String, List<CourseDto>> viewCoursesByInstructorV1() {

        List<CourseDto> listCourses = adminRepository.getCourseInfo();

        return listCourses.stream()
                .collect(Collectors.groupingBy(
                        CourseDto::instructorName
                ));
    }

    @Override
    public List<CourseInstructorStatDto> viewCoursesByInstructorV2() {
        return adminRepository.getCourseInstructorStat();
    }

    @Override
    public void updateLearnerProfile(
            String username,
            String field,
            String value) {

        learnerRepository.updateLearnerProfile(username, field, value);
    }
}
