package utility;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

public class TextParser {
    
    public static List<String> extractKeywords(String text) {
        if (text == null || text.trim().isEmpty()) return new ArrayList<>();
        
        // Split text on non-word boundaries and convert to lower case
        String[] tokens = text.toLowerCase().split("\\W+");
        List<String> rawTokens = Arrays.asList(tokens);
        List<String> keywords = new ArrayList<>();
        
        // Simple mock stop-words removal
        List<String> stopWords = Arrays.asList("and", "the", "for", "with", "a", "an", "to", "in", "of", "is", "it", "this");
        
        for (String token : rawTokens) {
            if (!stopWords.contains(token) && token.length() > 1 && !keywords.contains(token)) {
                keywords.add(token);
            }
        }
        return keywords;
    }
}