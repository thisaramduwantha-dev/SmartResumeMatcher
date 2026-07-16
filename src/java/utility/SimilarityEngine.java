package utility;

import java.util.*;

public class SimilarityEngine {

    /**
     * Calculates the Levenshtein Distance between two character sets (Edit Distance).
     */
    public static int calculateLevenshteinDistance(String source, String target) {
        if (source == null || target == null) return Integer.MAX_VALUE;
        int[][] distanceMatrix = new int[source.length() + 1][target.length() + 1];

        for (int i = 0; i <= source.length(); i++) distanceMatrix[i][0] = i;
        for (int j = 0; j <= target.length(); j++) distanceMatrix[0][j] = j;

        for (int i = 1; i <= source.length(); i++) {
            for (int j = 1; j <= target.length(); j++) {
                int cost = (source.charAt(i - 1) == target.charAt(j - 1)) ? 0 : 1;
                distanceMatrix[i][j] = Math.min(
                    Math.min(distanceMatrix[i - 1][j] + 1, distanceMatrix[i][j - 1] + 1),
                    distanceMatrix[i - 1][j - 1] + cost
                );
            }
        }
        return distanceMatrix[source.length()][target.length()];
    }

    /**
     * Calculates Jaccard Similarity (Intersection over Union).
     */
    public static double calculateJaccardSimilarity(Set<String> setA, Set<String> setB) {
        if (setA == null || setB == null || (setA.isEmpty() && setB.isEmpty())) return 0.0;
        
        Set<String> intersection = new HashSet<>(setA);
        intersection.retainAll(setB);
        
        Set<String> union = new HashSet<>(setA);
        union.addAll(setB);
        
        return (double) intersection.size() / union.size();
    }

    /**
     * Implements a local TF-IDF Engine mapping with Cosine Vector Evaluation.
     */
    public static double calculateCosineSimilarity(String document1, String document2) {
        if (document1 == null || document2 == null || document1.isEmpty() || document2.isEmpty()) return 0.0;

        Map<String, Integer> vector1 = buildTermFrequencyVector(document1);
        Map<String, Integer> vector2 = buildTermFrequencyVector(document2);

        Set<String> uniqueTerms = new HashSet<>();
        uniqueTerms.addAll(vector1.keySet());
        uniqueTerms.addAll(vector2.keySet());

        double dotProduct = 0.0;
        double normA = 0.0;
        double normB = 0.0;

        for (String term : uniqueTerms) {
            int freq1 = vector1.getOrDefault(term, 0);
            int freq2 = vector2.getOrDefault(term, 0);

            dotProduct += freq1 * freq2;
            normA += Math.pow(freq1, 2);
            normB += Math.pow(freq2, 2);
        }

        if (normA == 0.0 || normB == 0.0) return 0.0;
        return dotProduct / (Math.sqrt(normA) * Math.sqrt(normB));
    }

    private static Map<String, Integer> buildTermFrequencyVector(String text) {
        Map<String, Integer> wordsMap = new HashMap<>();
        String[] tokens = text.toLowerCase().replaceAll("[^a-zA-Z0-9 ]", "").split("\\s+");
        for (String token : tokens) {
            if (token.trim().length() > 1) {
                wordsMap.put(token, wordsMap.getOrDefault(token, 0) + 1);
            }
        }
        return wordsMap;
    }
}