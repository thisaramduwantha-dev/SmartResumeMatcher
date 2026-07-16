// පැරණි com.smartresume.model අයින් කරලා කෙළින්ම model විතරක් දාන්න
package model;

// java.util.List එක අනිවාර්යයෙන්ම import වෙන්න ඕනේ
import java.util.List;

public class Resume {
    private int id;
    private int userId;
    private String rawText;
    private String candidateName;
    private String email;
    private String phone;
    private List<Skill> skills;        // Skill.java එක මේ ෆෝල්ඩර් එකේම තිබිය යුතුයි
    private List<Experience> experiences; // Experience.java එක මේ ෆෝල්ඩර් එකේම තිබිය යුතුයි

    public Resume() {}

    public String getCandidateName() { return candidateName; }
    public void setCandidateName(String candidateName) { this.candidateName = candidateName; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }

    public Resume(int id, int userId, String rawText) {
        this.id = id;
        this.userId = userId;
        this.rawText = rawText;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }

    public String getRawText() { return rawText; }
    public void setRawText(String rawText) { this.rawText = rawText; }

    public List<Skill> getSkills() { return skills; }
    public void setSkills(List<Skill> skills) { this.skills = skills; }

    public List<Experience> getExperiences() { return experiences; }
    public void setExperiences(List<Experience> experiences) { this.experiences = experiences; }
}