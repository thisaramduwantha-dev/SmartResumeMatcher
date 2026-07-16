package utility;

import javax.mail.*;
import javax.mail.internet.*;
import java.util.Properties;

public class EmailService {
    private static final String SMTP_HOST = "smtp.gmail.com";
    private static final String SMTP_PORT = "587";
    private static final String SENDER_EMAIL = "smartresume.ai.notifications@gmail.com";
    private static final String SENDER_PASSWORD = "mockpassword123";

    public static void sendEmailAsync(final String recipient, final String subject, final String bodyText) {
        new Thread(() -> {
            sendEmailSync(recipient, subject, bodyText);
        }).start();
    }

    public static boolean sendEmailSync(String recipient, String subject, String bodyText) {
        Properties prop = new Properties();
        prop.put("mail.smtp.auth", "true");
        prop.put("mail.smtp.starttls.enable", "true");
        prop.put("mail.smtp.host", SMTP_HOST);
        prop.put("mail.smtp.port", SMTP_PORT);
        prop.put("mail.smtp.ssl.protocols", "TLSv1.2");

        Session session = Session.getInstance(prop, new javax.mail.Authenticator() {
            @Override
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(SENDER_EMAIL, SENDER_PASSWORD);
            }
        });

        try {
            Message message = new MimeMessage(session);
            message.setFrom(new InternetAddress(SENDER_EMAIL));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(recipient));
            message.setSubject(subject);
            message.setText(bodyText);

            try {
                // Attempt to send via JavaMail Transport
                Transport.send(message);
                System.out.println("[EMAIL SERVICE] Dispatching email to: " + recipient + " succeeded!");
                return true;
            } catch (AuthenticationFailedException e) {
                printMockEmail(recipient, subject, bodyText, "Authentication Failed (Using Simulated Fallback)");
            } catch (MessagingException e) {
                printMockEmail(recipient, subject, bodyText, "Network / Connect Timeout (Using Simulated Fallback)");
            }
        } catch (Exception e) {
            System.err.println("[EMAIL SERVICE ERROR] Exception setting up MimeMessage: " + e.getMessage());
            printMockEmail(recipient, subject, bodyText, "Mime Setup Failed (Using Simulated Fallback)");
        }
        return false;
    }

    private static void printMockEmail(String recipient, String subject, String body, String reason) {
        System.out.println("\n=======================================================================");
        System.out.println("[EMAIL SIMULATOR - FALLBACK] Reason: " + reason);
        System.out.println("To: " + recipient);
        System.out.println("From: " + SENDER_EMAIL);
        System.out.println("Subject: " + subject);
        System.out.println("Body:\n" + body);
        System.out.println("=======================================================================\n");
    }
}
