document.addEventListener("DOMContentLoaded", function() {
    console.log("Matching system client interface initialized configuration tracking running.");

    const matchForm = document.getElementById("matchingForm");
    if (matchForm) {
        matchForm.addEventListener("submit", function(event) {
            const jdInput = document.getElementById("jobDescription").value;
            if (jdInput.trim() === "") {
                alert("Please drop down or paste a valid job specification description layout target framework!");
                event.preventDefault();
            }
        });
    }
});

function dynamicCalculateScore(resumeLength, matches) {
    if (resumeLength === 0) return 0;
    let baselineScore = (matches / resumeLength) * 100;
    return Math.min(Math.round(baselineScore), 100);
}

