package com.familyexpense.service;

import com.familyexpense.model.Expense;
import com.familyexpense.repository.ExpenseRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
public class ExpenseService {

    private final ExpenseRepository expenseRepository;

    public ExpenseService(ExpenseRepository expenseRepository) {
        this.expenseRepository = expenseRepository;
    }

    @Transactional
    public Expense createExpense(Expense expense) {
        System.out.println("Creating expense: " + expense.getTitle() + " for user: " + expense.getUserId());
        return expenseRepository.save(expense);
    }

    public List<Expense> getExpensesByUser(String userId) {
        return expenseRepository.findByUserIdOrderByDateDesc(userId);
    }

    public List<Expense> getExpensesByUserAndDateRange(
            String userId,
            LocalDate startDate,
            LocalDate endDate
    ) {
        return expenseRepository.findByUserIdAndDateBetweenOrderByDateDesc(
                userId, startDate, endDate
        );
    }

    public Expense getExpenseById(String id) {
        return expenseRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Expense not found with id: " + id));
    }

    @Transactional
    public Expense updateExpense(String id, Expense expenseDetails) {
        Expense expense = getExpenseById(id);

        expense.setTitle(expenseDetails.getTitle());
        expense.setAmount(expenseDetails.getAmount());
        expense.setCategory(expenseDetails.getCategory());
        expense.setDescription(expenseDetails.getDescription());
        expense.setDate(expenseDetails.getDate());
        expense.setIsIncome(expenseDetails.getIsIncome());

        System.out.println("Updating expense: " + id);
        return expenseRepository.save(expense);
    }

    @Transactional
    public void deleteExpense(String id) {
        System.out.println("Deleting expense: " + id);
        expenseRepository.deleteById(id);
    }

    // Analytics Methods
    public Map<String, Object> getAnalytics(
            String userId,
            LocalDate startDate,
            LocalDate endDate
    ) {
        Map<String, Object> analytics = new HashMap<>();

        // Total expenses
        Double totalExpenses = expenseRepository.calculateTotalByUserAndDateRange(
                userId, startDate, endDate, false
        );
        analytics.put("totalExpenses", totalExpenses != null ? totalExpenses : 0.0);

        // Total income
        Double totalIncome = expenseRepository.calculateTotalByUserAndDateRange(
                userId, startDate, endDate, true
        );
        analytics.put("totalIncome", totalIncome != null ? totalIncome : 0.0);

        // Balance
        double balance = (totalIncome != null ? totalIncome : 0.0)
                - (totalExpenses != null ? totalExpenses : 0.0);
        analytics.put("balance", balance);

        // Category breakdown
        List<Object[]> categoryTotals = expenseRepository.getCategoryTotals(
                userId, startDate, endDate
        );
        Map<String, Double> categoryBreakdown = new HashMap<>();
        for (Object[] row : categoryTotals) {
            categoryBreakdown.put((String) row[0], (Double) row[1]);
        }
        analytics.put("categoryBreakdown", categoryBreakdown);

        // Expense count
        List<Expense> expenses = getExpensesByUserAndDateRange(userId, startDate, endDate);
        analytics.put("expenseCount", expenses.size());

        System.out.println("Generated analytics for user: " + userId + " from " + startDate + " to " + endDate);

        return analytics;
    }

    public List<Expense> getExpensesByCategory(String userId, String category) {
        List<Expense> allExpenses = getExpensesByUser(userId);
        return allExpenses.stream()
                .filter(e -> e.getCategory().equalsIgnoreCase(category))
                .toList();
    }
}