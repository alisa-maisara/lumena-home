package lumenaModel;

public class Notification {
    private String title;
    private String content;
    private String timeAgo;
    private String iconClass; 
    private boolean isRead;

    public Notification(String title, String content, String timeAgo, String iconClass, boolean isRead) {
        this.title = title;
        this.content = content;
        this.timeAgo = timeAgo;
        this.iconClass = iconClass;
        this.isRead = isRead;
    }

    public String getTitle() { return title; }
    public String getContent() { return content; }
    public String getTimeAgo() { return timeAgo; }
    public String getIconClass() { return iconClass; }
    public boolean isRead() { return isRead; }
}