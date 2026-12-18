package com.dao.impl;

import com.dao.AdminDao;
import com.dto.CourseDto;
import com.dto.InstructorDto;
import com.dto.LearnerDto;
import com.model.Instructor;
import com.repository.AdminRepository;
import com.utility.CourseSortUtility;

import java.util.Comparator;
import java.util.List;
import java.util.Scanner;

public class AdminDaoImpl implements AdminDao {

    private AdminRepository adminRepository;

    Scanner sc = new Scanner(System.in);

    // Default constructor for LMS application
    public AdminDaoImpl() {
        this.adminRepository = new AdminRepository();
    }

    // Constructor for Mockito testing
    public AdminDaoImpl(AdminRepository adminRepository) {
        this.adminRepository = adminRepository;
    }

    @Override
    public List<CourseDto> getCourseInfo() {
        return adminRepository.getCourseInfo();
    }

    @Override
    public List<LearnerDto> getLearnerInfo() {
        return adminRepository.getLearnerInfo();
    }

    @Override
    public List<InstructorDto> getInstructorInfo() {
        return adminRepository.getInstructorInfo();
    }

    @Override
    public void onboardInstructor(Instructor instructor) {
        adminRepository.onboardInstructor(instructor);
    }

    @Override
    public List<CourseDto> getCourseInfoByDepartment() {

        List<CourseDto> list = adminRepository.getCourseInfo();

        List<String> listDept = list.stream()
                .map(CourseDto::departmentName)
                .distinct()
                .toList();

        int count = 1;

        for (String dept : listDept) {
            System.out.println("Press " + count++ + " for " + dept);
        }

        if (listDept.isEmpty()) {
            System.out.println("No departments available.");
            return List.of();
        }

        int input;

        try {
            input = Integer.parseInt(sc.nextLine());
        } catch (NumberFormatException e) {
            System.out.println("Invalid department.");
            return List.of();
        }

        if (input < 1 || input > listDept.size()) {
            System.out.println("Invalid department.");
            return List.of();
        }

        return list.stream()
                .filter(dto ->
                        dto.departmentName().equals(listDept.get(input - 1)))
                .toList();
    }

    @Override
    public List<CourseDto> getCourseInfoWithSorting() {

        List<CourseDto> list = adminRepository.getCourseInfo();

        System.out.println("1 for Sorting by fee ASC");
        System.out.println("2 for Sorting by fee DESC");
        System.out.println("3 for Sorting by natural order of Id");
        System.out.println("4 for Sorting by course name");

        int input;

        try {
            input = Integer.parseInt(sc.nextLine());
        } catch (NumberFormatException e) {
            System.out.println("Invalid input.");
            return List.of();
        }

        switch (input) {

            case 1 -> {
                System.out.println("Courses sorted by fee ASC");
                return list.stream()
                        .sorted(new CourseSortUtility())
                        .toList();
            }

            case 2 -> {
                return list.stream()
                        .sorted(Comparator.comparingDouble(
                                CourseDto::fee).reversed())
                        .toList();
            }

            case 3 -> {
                return list.stream()
                        .sorted(Comparator.comparingInt(
                                CourseDto::courseId))
                        .toList();
            }

            case 4 -> {
                return list.stream()
                        .sorted(Comparator.comparing(
                                CourseDto::courseName,
                                String.CASE_INSENSITIVE_ORDER))
                        .toList();
            }

            default -> {
                System.out.println("Invalid input.");
                return List.of();
            }
        }
    }

    @Override
    public void deleteLearner(int learnerId) {
        adminRepository.deleteLearner(learnerId);
    }
}