package model;

public class JobDescription {
    private int jobId;
    private String title;
    private String requiredSkills;
    private double minYearsExperience;
    private String targetDegree;
    private String location;
    private String companyName;
    private String salaryRange;

    public int getJobId() { return jobId; }
    public void setJobId(int jobId) { this.jobId = jobId; }
    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }
    public String getRequiredSkills() { return requiredSkills; }
    public void setRequiredSkills(String requiredSkills) { this.requiredSkills = requiredSkills; }
    public double getMinYearsExperience() { return minYearsExperience; }
    public void setMinYearsExperience(double minYearsExperience) { this.minYearsExperience = minYearsExperience; }
    public String getTargetDegree() { return targetDegree; }
    public void setTargetDegree(String targetDegree) { this.targetDegree = targetDegree; }
    public String getLocation() { return location; }
    public void setLocation(String location) { this.location = location; }
    public String getCompanyName() { return companyName; }
    public void setCompanyName(String companyName) { this.companyName = companyName; }
    public String getSalaryRange() { return salaryRange; }
    public void setSalaryRange(String salaryRange) { this.salaryRange = salaryRange; }
}