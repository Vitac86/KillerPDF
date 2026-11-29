namespace KillerPDF.Services
{
    /// <summary>External browser launches are deliberately disabled in this offline fork.</summary>
    internal static class WebLink
    {
        internal static void Open(string url)
        {
            // Do not pass a URL or document-derived data to any external process.
            // No shell execution, browser launch or network request.
        }
    }
}
