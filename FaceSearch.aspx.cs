
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Web.UI;
using MySql.Data.MySqlClient;

namespace SmartPhotoGallery
{
    public partial class FaceSearchPage : Page
    {
        private const double MinimumSimilarity = 0.45;

        protected void Page_Load(object sender, EventArgs e)
        {
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            string query = txtSearch.Text.Trim();

            // Clear previous results.
            pnlResults.Visible = false;
            rptResults.DataSource = null;
            rptResults.DataBind();
            lblStatus.Text = "";

            if (String.IsNullOrWhiteSpace(query))
            {
                lblStatus.Text =
                    "Please enter a person name or designation.";

                return;
            }

            try
            {
                List<FaceSearchResult> results =
                    new List<FaceSearchResult>();

                string connectionString =
                    ConfigurationManager
                    .ConnectionStrings["GalleryDb"]
                    .ConnectionString;

                using (MySqlConnection connection =
                    new MySqlConnection(connectionString))
                {
                    connection.Open();

                    string sql = @"
                        SELECT DISTINCT
                            ph.PhotoId,
                            ph.FileName,
                            ph.RelativePath,
                            e.YearName,
                            e.EventName

                        FROM facematches fm

                        INNER JOIN persons p
                            ON fm.PersonId = p.PersonId

                        INNER JOIN photos ph
                            ON fm.PhotoId = ph.PhotoId

                        INNER JOIN events e
                            ON ph.EventId = e.EventId

                        WHERE
                            p.IsDeleted = 0

                            AND fm.Similarity >= @MinimumSimilarity

                            AND (
                                p.PersonName LIKE @SearchQuery
                                OR
                                p.Designation LIKE @SearchQuery
                            )

                        ORDER BY
                            e.YearName DESC,
                            e.EventName,
                            ph.FileName;
                    ";

                    using (MySqlCommand command =
                        new MySqlCommand(sql, connection))
                    {
                        command.Parameters.AddWithValue(
                            "@MinimumSimilarity",
                            MinimumSimilarity
                        );

                        command.Parameters.AddWithValue(
                            "@SearchQuery",
                            "%" + query + "%"
                        );

                        using (MySqlDataReader reader =
                            command.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                FaceSearchResult photo =
                                    new FaceSearchResult();

                                photo.PhotoId =
                                    Convert.ToInt32(
                                        reader["PhotoId"]
                                    );

                                photo.FileName =
                                    Convert.ToString(
                                        reader["FileName"]
                                    );

                                photo.RelativePath =
                                    Convert.ToString(
                                        reader["RelativePath"]
                                    );

                                photo.YearName =
                                    Convert.ToString(
                                        reader["YearName"]
                                    );

                                photo.EventName =
                                    Convert.ToString(
                                        reader["EventName"]
                                    );

                                photo.ImageUrl =
                                    GalleryConfig.ToImageUrl(
                                        photo.RelativePath
                                    );

                                results.Add(photo);
                            }
                        }
                    }
                }

                if (results.Count == 0)
                {
                    lblStatus.Text =
                        "No matching photographs found for: "
                        + Server.HtmlEncode(query);

                    return;
                }

                rptResults.DataSource = results;
                rptResults.DataBind();

                pnlResults.Visible = true;

                lblStatus.Text =
                    results.Count
                    + " matching photograph(s) found.";

            }
            catch (Exception ex)
            {
                lblStatus.Text =
                    "Search error: "
                    + Server.HtmlEncode(ex.Message);
            }
        }
    }

    public class FaceSearchResult
    {
        public int PhotoId { get; set; }

        public string FileName { get; set; }

        public string RelativePath { get; set; }

        public string YearName { get; set; }

        public string EventName { get; set; }

        public string ImageUrl { get; set; }
    }
}
