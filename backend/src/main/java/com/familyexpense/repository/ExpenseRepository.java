package com.familyexpense.repository;

import com.familyexpense.model.Expense;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.util.List;

@Repository
public interface ExpenseRepository extends JpaRepository<Expense, String> {

    List<Expense> findByUserIdOrderByDateDesc(String userId);

    List<Expense> findByUserIdAndDateBetweenOrderByDateDesc(
            String userId,
            LocalDate startDate,
            LocalDate endDate
    );

    @Query("SELECT e FROM Expense e WHERE e.userId = :userId " +
            "AND e.date >= :startDate AND e.date <= :endDate " +
            "AND e.isIncome = false")
    List<Expense> findExpensesByUserAndDateRange(
            @Param("userId") String userId,
            @Param("startDate") LocalDate startDate,
            @Param("endDate") LocalDate endDate
    );

    @Query("SELECT SUM(e.amount) FROM Expense e WHERE e.userId = :userId " +
            "AND e.date >= :startDate AND e.date <= :endDate " +
            "AND e.isIncome = :isIncome")
    Double calculateTotalByUserAndDateRange(
            @Param("userId") String userId,
            @Param("startDate") LocalDate startDate,
            @Param("endDate") LocalDate endDate,
            @Param("isIncome") Boolean isIncome
    );

    @Query("SELECT e.category, SUM(e.amount) FROM Expense e " +
            "WHERE e.userId = :userId AND e.date >= :startDate " +
            "AND e.date <= :endDate AND e.isIncome = false " +
            "GROUP BY e.category")
    List<Object[]> getCategoryTotals(
            @Param("userId") String userId,
            @Param("startDate") LocalDate startDate,
            @Param("endDate") LocalDate endDate
    );
}