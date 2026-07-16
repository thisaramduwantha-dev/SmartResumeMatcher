package model;

public class Experience {
    private int expId;
    private int resumeId;
    private String companyName;
    private String jobTitle;
    private double yearsExperience;

    public Experience() {}

    public int getExpId() { return expId; }
    public void setExpId(int expId) { this.expId = expId; }

    public int getResumeId() { return resumeId; }
    public void setResumeId(int resumeId) { this.resumeId = resumeId; }

    public String getCompanyName() { return companyName; }
    public void setCompanyName(String companyName) { this.companyName = companyName; }

    public String getJobTitle() { return jobTitle; }
    public void setJobTitle(String jobTitle) { this.jobTitle = jobTitle; }

    public double getYearsExperience() { return yearsExperience; }
    public void setYearsExperience(double yearsExperience) { this.yearsExperience = yearsExperience; }
}
