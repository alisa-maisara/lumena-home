package lumenaModel;

public class Chat {
    private String participantName;
    private String lastMessage;
    private String lastMessageTime;
    private int unreadCount;
    private String type; 

    public Chat(String participantName, String lastMessage, String lastMessageTime, int unreadCount, String type) {
        this.participantName = participantName;
        this.lastMessage = lastMessage;
        this.lastMessageTime = lastMessageTime;
        this.unreadCount = unreadCount;
        this.type = type;
    }

    public String getParticipantName() { return participantName; }
    public String getLastMessage() { return lastMessage; }
    public String getLastMessageTime() { return lastMessageTime; }
    public int getUnreadCount() { return unreadCount; }
    public String getType() { return type; }
}