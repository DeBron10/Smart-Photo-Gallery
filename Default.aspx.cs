
using System;
using System.Collections.Generic;
using System.IO;
using System.Net;
using System.Text;
using System.Web;
using System.Web.Script.Serialization;
using System.Web.UI;

namespace SmartPhotoGallery
{
    public partial class DefaultPage : Page
    {
        private const double MinimumSimilarity = 0.45;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                try
                {
                    PhotoSync.SyncArchive();
                }
                catch (Exception ex)
                {
                    System.Diagnostics.Debug.WriteLine(
                        "Photo synchronization error: " + ex.Message);
                }

                rptYears.DataSource = FolderScanner.GetYears();
                rptYears.DataBind();
            }
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            string query = txtSearch.Text.Trim();
            string searchType = ddlSearchType.SelectedValue;

            pnlPersonResults.Visible = false;
            rptPersonResults.DataSource = null;
            rptPersonResults.DataBind();
            lblMessage.Text = "";

            if (String.IsNullOrWhiteSpace(query))
            {
                lblMessage.Text = "Please enter something to search.";
                return;
            }

            // Existing event search remains unchanged.
            if (searchType == "Event")
            {
                Response.Redirect(
                    "SearchResults.aspx?q=" +
                    Server.UrlEncode(query));
                return;
            }

            // Person name and designation search.
            SearchPersonPhotos(query);
        }

        private void SearchPersonPhotos(string query)
        {
            try
            {
                string apiUrl =
                    GalleryConfig.FaceApiUrl.TrimEnd('/') +
                    "/search-person";

                JavaScriptSerializer serializer =
                    new JavaScriptSerializer();

                serializer.MaxJsonLength = Int32.MaxValue;

                Dictionary<string, string> requestData =
                    new Dictionary<string, string>();

                requestData.Add("query", query);

                string jsonRequest =
                    serializer.Serialize(requestData);

                byte[] requestBytes =
                    Encoding.UTF8.GetBytes(jsonRequest);

                HttpWebRequest request =
                    (HttpWebRequest)WebRequest.Create(apiUrl);

                request.Method = "POST";
                request.ContentType = "application/json";
                request.Accept = "application/json";
                request.Timeout = 60000;
                request.ReadWriteTimeout = 60000;
                request.ContentLength = requestBytes.Length;

                using (Stream requestStream = request.GetRequestStream())
                {
                    requestStream.Write(
                        requestBytes, 0, requestBytes.Length);
                }

                string jsonResponse;

                using (HttpWebResponse response =
                    (HttpWebResponse)request.GetResponse())
                using (StreamReader reader =
                    new StreamReader(response.GetResponseStream()))
                {
                    jsonResponse = reader.ReadToEnd();
                }

                HomeSearchApiResponse apiResult =
                    serializer.Deserialize<HomeSearchApiResponse>(
                        jsonResponse);

                if (apiResult == null || apiResult.results == null)
                {
                    lblMessage.Text =
                        "No results received from face search service.";
                    return;
                }

                List<HomeSearchPhoto> photos =
                    new List<HomeSearchPhoto>();

                foreach (HomeSearchPhoto photo in apiResult.results)
                {
                    if (photo == null)
                        continue;

                    // Exclude invalid scores and scores below 45%.
                    if (Double.IsNaN(photo.Similarity) ||
                        Double.IsInfinity(photo.Similarity) ||
                        photo.Similarity < MinimumSimilarity)
                    {
                        continue;
                    }

                    if (String.IsNullOrWhiteSpace(photo.RelativePath))
                        continue;

                    photo.ImageUrl =
                        GalleryConfig.ToImageUrl(photo.RelativePath);

                    photos.Add(photo);
                }

                if (photos.Count == 0)
                {
                    pnlPersonResults.Visible = false;

                    lblMessage.Text =
                        "No matching photos found with similarity " +
                        "of 45% or higher for: " +
                        Server.HtmlEncode(query);

                    return;
                }

                rptPersonResults.DataSource = photos;
                rptPersonResults.DataBind();

                pnlPersonResults.Visible = true;

                lblMessage.Text =
                    photos.Count +
                    " matching photo(s) found with similarity " +
                    "of 45% or higher. Please review the matches.";

            }
            catch (WebException ex)
            {
                string errorMessage = ex.Message;

                if (ex.Response != null)
                {
                    using (Stream responseStream =
                        ex.Response.GetResponseStream())
                    {
                        if (responseStream != null)
                        {
                            using (StreamReader reader =
                                new StreamReader(responseStream))
                            {
                                errorMessage = reader.ReadToEnd();
                            }
                        }
                    }
                }

                lblMessage.Text =
                    "Face search service error: " +
                    Server.HtmlEncode(errorMessage);
            }
            catch (Exception ex)
            {
                lblMessage.Text =
                    "Search error: " +
                    Server.HtmlEncode(ex.Message);
            }
        }

        // Private page-specific response classes.
        // These names do not conflict with FaceSearch.aspx.cs.

        public class HomeSearchApiResponse
        {
            public string status { get; set; }
            public int total_photos { get; set; }
            public string query { get; set; }

            public List<HomeSearchPhoto> results { get; set; }
        }

        public class HomeSearchPhoto
        {
            public int PersonId { get; set; }
            public string PersonName { get; set; }
            public string Designation { get; set; }

            public int PhotoId { get; set; }
            public string FileName { get; set; }
            public string RelativePath { get; set; }

            public string YearName { get; set; }
            public string EventName { get; set; }

            public double Similarity { get; set; }
            public int Reviewed { get; set; }

            public string ImageUrl { get; set; }

            public double SimilarityPercent
            {
                get
                {
                    return Math.Round(Similarity * 100, 1);
                }
            }
        }
    }
}
