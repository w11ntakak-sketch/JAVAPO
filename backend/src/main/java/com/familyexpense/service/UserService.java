package com.familyexpense.service;

import com.familyexpense.model.User;
import com.familyexpense.repository.UserRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;

@Service
public class UserService {

    private final UserRepository userRepository;

    public UserService(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    @Transactional
    public User syncUser(User user) {
        System.out.println("Syncing user: " + user.getEmail());

        Optional<User> existingUser = userRepository.findById(user.getId());

        if (existingUser.isPresent()) {
            User existing = existingUser.get();
            existing.setName(user.getName());
            existing.setPhotoUrl(user.getPhotoUrl());
            existing.setCurrency(user.getCurrency());
            existing.setMonthlyBudget(user.getMonthlyBudget());
            return userRepository.save(existing);
        } else {
            return userRepository.save(user);
        }
    }

    public Optional<User> getUserById(String id) {
        return userRepository.findById(id);
    }

    public Optional<User> getUserByEmail(String email) {
        return userRepository.findByEmail(email);
    }

    public List<User> getAllUsers() {
        return userRepository.findAll();
    }

    @Transactional
    public User updateUser(String id, User userDetails) {
        User user = userRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("User not found with id: " + id));

        user.setName(userDetails.getName());
        user.setPhotoUrl(userDetails.getPhotoUrl());
        user.setCurrency(userDetails.getCurrency());
        user.setMonthlyBudget(userDetails.getMonthlyBudget());

        return userRepository.save(user);
    }

    @Transactional
    public void deleteUser(String id) {
        userRepository.deleteById(id);
    }

    public boolean existsByEmail(String email) {
        return userRepository.existsByEmail(email);
    }
}