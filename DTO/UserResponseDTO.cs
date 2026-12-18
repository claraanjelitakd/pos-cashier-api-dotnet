namespace UAS_POS_CLARA.DTO
{
    // Returned by the user endpoints. It has no Password field, so password hashes never leave the API.
    public class UserResponseDTO
    {
        public string Username { get; set; } = null!;
        public string Email { get; set; } = null!;
    }
}
