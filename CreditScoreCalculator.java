package com.csms.service;

import java.util.ArrayList;
import java.util.List;

public class CreditScoreCalculator {

    public static class ScoreResult {
        public int scoreValue;
        public String scoreRange;
        public List<String> improvementSuggestions;

        public ScoreResult(int scoreValue, String scoreRange, List<String> suggestions) {
            this.scoreValue = scoreValue;
            this.scoreRange = scoreRange;
            this.improvementSuggestions = suggestions;
        }
    }

    /**
     * Calculates credit score (300 - 900 scale) based on payment consistency,
     * credit utilization ratio, and active account mix.
     */
    public ScoreResult calculateScore(int onTimePayments, int totalPayments,
                                      double totalCreditLimit, double totalOutstanding,
                                      int activeAccounts) {
        List<String> suggestions = new ArrayList<>();
        double baseScore = 300.0;

        // 1. Payment History Weight (40% -> up to 240 points)
        double paymentRatio = (totalPayments > 0) ? (double) onTimePayments / totalPayments : 1.0;
        baseScore += paymentRatio * 240;
        if (paymentRatio < 0.95) {
            suggestions.add("Ensure all upcoming EMI and credit card bills are paid on or before the due date.");
        }

        // 2. Credit Utilization Ratio Weight (35% -> up to 210 points)
        double utilization = (totalCreditLimit > 0) ? (totalOutstanding / totalCreditLimit) : 0.0;
        double utilizationScore = Math.max(0, (1.0 - utilization)) * 210;
        baseScore += utilizationScore;
        if (utilization > 0.30) {
            suggestions.add("Keep your credit utilization below 30% of your total credit limit.");
        }

        // 3. Credit Mix & Active Accounts Weight (25% -> up to 150 points)
        double accountScore = Math.min(activeAccounts * 30, 150);
        baseScore += accountScore;
        if (activeAccounts < 2) {
            suggestions.add("Maintain a healthy mix of active credit accounts over time to build credit age.");
        }

        int finalScore = (int) Math.min(900, Math.max(300, Math.round(baseScore)));
        String range = determineScoreRange(finalScore);

        if (suggestions.isEmpty()) {
            suggestions.add("Great job! Maintain low credit utilization and timely payments to sustain your score.");
        }

        return new ScoreResult(finalScore, range, suggestions);
    }

    private String determineScoreRange(int score) {
        if (score >= 750) return "Excellent";
        if (score >= 700) return "Good";
        if (score >= 650) return "Fair";
        return "Poor";
    }
}