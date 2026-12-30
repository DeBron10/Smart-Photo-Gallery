
using System;
using System.Collections;
using System.Collections.Generic;
using System.IO;
using System.Net;
using System.Text;
using System.Web;
using System.Web.Script.Serialization;
using System.Web.UI;
using System.Web.UI.WebControls;
using MySql.Data.MySqlClient;
using System.Configuration;
using System.Globalization;

public partial class PersonManagementPage : Page
{
    private const string API_URL = "http://127.0.0.1:5006";

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            LoadRegisteredPeople();

            if (Session["PersonMessage"] != null)
            {
                lblMessage.CssClass = "message success";
                lblMessage.Text = Session["PersonMessage"].ToString();

                Session.Remove("PersonMessage");
            }

            if (Session["DeleteMessage"] != null)
            {
                lblMessage.CssClass = "message success";
                lblMessage.Text = Session["DeleteMessage"].ToString();
                Session.Remove("DeleteMessage");
            }
        }
    }

    public class PersonRow
    {
        public int SerialNo { get; set; }

        public int PersonId { get; set; }
        public string PersonName { get; set; }
        public string Designation { get; set; }
        public string CreatedAt { get; set; }
        public int MatchedPhotos { get; set; }
    }



    protected void btnRegister_Click(object sender, EventArgs e)
    {
        lblMessage.Text = "";

        string savedImagePath = null;
        bool registrationSaved = false;

        try
        {
            string personName = txtPersonName.Text.Trim();
            string designation = txtDesignation.Text.Trim();

            // Validate person name.
            if (String.IsNullOrWhiteSpace(personName))
            {
                ShowError("Please enter person name.");
                return;
            }

            if (personName.Length > 200)
            {
                ShowError("Person name cannot exceed 200 characters.");
                return;
            }

            // Validate designation.
            if (String.IsNullOrWhiteSpace(designation))
            {
                ShowError("Please enter designation.");
                return;
            }

            if (designation.Length > 200)
            {
                ShowError("Designation cannot exceed 200 characters.");
                return;
            }

            // Validate uploaded photograph.
            if (!fuReferencePhoto.HasFile)
            {
                ShowError("Please select a reference photograph.");
                return;
            }

            string extension =
                Path.GetExtension(fuReferencePhoto.FileName)
                .ToLowerInvariant();

            string[] allowedExtensions =
            {
            ".jpg", ".jpeg", ".png", ".bmp"
        };

            if (Array.IndexOf(allowedExtensions, extension) < 0)
            {
                ShowError("Invalid photograph format.");
                return;
            }

            if (fuReferencePhoto.PostedFile.ContentLength <= 0 ||
                fuReferencePhoto.PostedFile.ContentLength > 10 * 1024 * 1024)
            {
                ShowError(
                    "Photograph must be greater than 0 bytes and no larger than 10 MB.");
                return;
            }

            // Save uploaded reference photograph.
            string folder =
                Server.MapPath("~/App_Data/PersonReferencePhotos/");

            if (!Directory.Exists(folder))
            {
                Directory.CreateDirectory(folder);
            }

            string fileName =
                Guid.NewGuid().ToString("N") + extension;

            savedImagePath = Path.Combine(folder, fileName);

            fuReferencePhoto.SaveAs(savedImagePath);

            // Insert person details directly into MySQL.
            // No Python API or face embedding generation.
            InsertPerson(
                personName,
                designation,
                savedImagePath
            );

            registrationSaved = true;

            // Store success message temporarily.
            Session["PersonMessage"] =
                "Person registered successfully.";

            // Redirect to GET to prevent duplicate registration on refresh.
            Response.Redirect(Request.RawUrl, false);

            Context.ApplicationInstance.CompleteRequest();

            return;
        }
        catch (Exception ex)
        {
            if (!registrationSaved)
            {
                TryDeleteFile(savedImagePath);
            }

            ShowError("Registration error: " + ex.Message);
        }
    }






    private int InsertPerson(
        string personName,
        string designation,
        string imagePath)
    {
        string connectionString =
            ConfigurationManager
            .ConnectionStrings["GalleryDb"]
            .ConnectionString;

        using (MySqlConnection connection =
            new MySqlConnection(connectionString))
        {
            connection.Open();

            MySqlTransaction transaction = null;
            bool lockAcquired = false;

            try
            {
                // Prevent simultaneous registrations from generating
                // the same PersonId.
                using (MySqlCommand lockCommand =
                    new MySqlCommand(
                        "SELECT GET_LOCK('smart_gallery_person_id_lock', 15);",
                        connection))
                {
                    object lockResult = lockCommand.ExecuteScalar();

                    lockAcquired =
                        lockResult != null &&
                        lockResult != DBNull.Value &&
                        Convert.ToInt32(lockResult) == 1;
                }

                if (!lockAcquired)
                {
                    throw new Exception(
                        "Could not generate a new Person ID. Please try again.");
                }

                transaction = connection.BeginTransaction();

                int personId;

                // STEP 1: Generate the next PersonId.
                // Include deleted records so IDs are never reused.
                string maxIdQuery = @"
                SELECT COALESCE(MAX(PersonId), 0) + 1
                FROM persons;";

                using (MySqlCommand command =
                    new MySqlCommand(
                        maxIdQuery,
                        connection,
                        transaction))
                {
                    personId = Convert.ToInt32(
                        command.ExecuteScalar());
                }

                // STEP 2: Insert person details.
                string personQuery = @"
                INSERT INTO persons
                (
                    PersonId,
                    PersonName,
                    Designation,
                    ReferencePhotoPath,
                    IsDeleted
                )
                VALUES
                (
                    @PersonId,
                    @PersonName,
                    @Designation,
                    @ReferencePhotoPath,
                    0
                );";

                using (MySqlCommand command =
                    new MySqlCommand(
                        personQuery,
                        connection,
                        transaction))
                {
                    command.Parameters.AddWithValue(
                        "@PersonId", personId);

                    command.Parameters.AddWithValue(
                        "@PersonName", personName);

                    command.Parameters.AddWithValue(
                        "@Designation", designation);

                    command.Parameters.AddWithValue(
                        "@ReferencePhotoPath", imagePath);

                    command.ExecuteNonQuery();
                }

                // No personfaces INSERT here.
                // Python will generate and cache the embedding
                // during the matching process when necessary.

                transaction.Commit();
                transaction = null;

                return personId;
            }
            catch
            {
                if (transaction != null)
                {
                    transaction.Rollback();
                }

                throw;
            }
            finally
            {
                // Always release the named lock.
                if (lockAcquired)
                {
                    try
                    {
                        using (MySqlCommand releaseCommand =
                            new MySqlCommand(
                                "SELECT RELEASE_LOCK('smart_gallery_person_id_lock');",
                                connection))
                        {
                            releaseCommand.ExecuteScalar();
                        }
                    }
                    catch
                    {
                        // Closing the connection also releases the lock.
                    }
                }
            }
        }
    }





    private void LoadRegisteredPeople()
    {
        List<PersonRow> people = new List<PersonRow>();

        try
        {
            string connectionString =
                ConfigurationManager
                .ConnectionStrings["GalleryDb"]
                .ConnectionString;

            string query = @"
    SELECT
        p.PersonId,
        p.PersonName,
        p.Designation,
        p.ReferencePhotoPath,
        p.CreatedAt,
        COUNT(DISTINCT fm.PhotoId) AS MatchedPhotos
    FROM persons p

    LEFT JOIN facematches fm
        ON p.PersonId = fm.PersonId

    WHERE p.IsDeleted = 0

    GROUP BY
        p.PersonId,
        p.PersonName,
        p.Designation,
        p.ReferencePhotoPath,
        p.CreatedAt

    ORDER BY p.PersonId DESC;";

            using (MySqlConnection connection =
                new MySqlConnection(connectionString))
            {
                connection.Open();

                using (MySqlCommand command =
                    new MySqlCommand(query, connection))
                {
                    using (MySqlDataReader reader =
                        command.ExecuteReader())
                    {
                        while (reader.Read())
                        {
                            PersonRow row = new PersonRow();

                            row.PersonId =
                                Convert.ToInt32(reader["PersonId"]);

                            row.PersonName =
                                Convert.ToString(reader["PersonName"]);

                            row.Designation =
                                Convert.ToString(reader["Designation"]);

                            row.CreatedAt =
                                reader["CreatedAt"] == DBNull.Value
                                ? ""
                                : Convert.ToString(reader["CreatedAt"]);

                            row.MatchedPhotos =
                                Convert.ToInt32(reader["MatchedPhotos"]);

                            people.Add(row);
                        }
                    }
                }
            }

            // Generate display-only serial numbers.
            for (int i = 0; i < people.Count; i++)
            {
                people[i].SerialNo = i + 1;
            }

            // Bind records to the existing Repeater.
            rptPersons.DataSource = people;
            rptPersons.DataBind();

            pnlEmpty.Visible = (people.Count == 0);
        }
        catch (Exception ex)
        {
            rptPersons.DataSource = null;
            rptPersons.DataBind();

            pnlEmpty.Visible = false;

            ShowError(
                "Unable to load registered people: " + ex.Message
            );
        }
    }


    //private void LoadRegisteredPeople()
    //{
    //    try
    //    {
    //        string response = CallGetApi("/persons");

    //        Dictionary<string, object> result =
    //            DeserializeResponse(response);

    //        List<PersonRow> people = new List<PersonRow>();

    //        if (result != null &&
    //            result.ContainsKey("status") &&
    //            result["status"] != null &&
    //            result["status"].ToString() == "success" &&
    //            result.ContainsKey("persons"))
    //        {
    //            ArrayList apiPersons = result["persons"] as ArrayList;

    //            if (apiPersons != null)
    //            {
    //                foreach (object item in apiPersons)
    //                {
    //                    Dictionary<string, object> person =
    //                        item as Dictionary<string, object>;

    //                    if (person == null)
    //                        continue;

    //                    PersonRow row = new PersonRow();

    //                    row.PersonId = GetInt(person, "PersonId");
    //                    row.PersonName = GetString(person, "PersonName");
    //                    row.Designation = GetString(person, "Designation");
    //                    row.CreatedAt = GetString(person, "CreatedAt");
    //                    row.MatchedPhotos = GetInt(person, "MatchedPhotos");

    //                    people.Add(row);
    //                }
    //            }
    //        }

    //        rptPersons.DataSource = people;
    //        rptPersons.DataBind();

    //        pnlEmpty.Visible = (people.Count == 0);
    //    }
    //    catch (Exception ex)
    //    {
    //        rptPersons.DataSource = null;
    //        rptPersons.DataBind();

    //        pnlEmpty.Visible = false;
    //        ShowError("Unable to load registered people: " + ex.Message);
    //    }
    //}




    protected void rptPersons_ItemCommand(
        object source,
        RepeaterCommandEventArgs e)
    {
        if (e.CommandName != "DeletePerson")
            return;

        int personId;

        if (!Int32.TryParse(
            Convert.ToString(e.CommandArgument), out personId) ||
            personId <= 0)
        {
            ShowError("Invalid person ID.");
            return;
        }

        try
        {
            string connectionString =
                ConfigurationManager
                .ConnectionStrings["GalleryDb"]
                .ConnectionString;

            string query = @"
            UPDATE persons
            SET IsDeleted = 1
            WHERE PersonId = @PersonId
              AND IsDeleted = 0;";

            int affectedRows;

            using (MySqlConnection connection =
                new MySqlConnection(connectionString))
            {
                connection.Open();

                using (MySqlCommand command =
                    new MySqlCommand(query, connection))
                {
                    command.Parameters.AddWithValue(
                        "@PersonId", personId);

                    affectedRows = command.ExecuteNonQuery();
                }
            }

            if (affectedRows == 1)
            {
                Session["DeleteMessage"] =
                    "Person deleted successfully.";

                Response.Redirect(Request.RawUrl, false);

                Context.ApplicationInstance.CompleteRequest();

                return;
            }
            else
            {
                ShowError(
                    "Person was not found or is already deleted.");

                LoadRegisteredPeople();
            }
        }
        catch (Exception ex)
        {
            ShowError("Delete error: " + ex.Message);
        }
    }




    //protected void rptPersons_ItemCommand(
    //    object source,
    //    RepeaterCommandEventArgs e)
    //{
    //    if (e.CommandName != "DeletePerson")
    //        return;

    //    int personId;

    //    if (!Int32.TryParse(
    //        Convert.ToString(e.CommandArgument), out personId) ||
    //        personId <= 0)
    //    {
    //        ShowError("Invalid person ID.");
    //        return;
    //    }

    //    try
    //    {
    //        Dictionary<string, string> data =
    //            new Dictionary<string, string>();

    //        data.Add("person_id", personId.ToString());

    //        string response = CallPostApi("/delete-person", data);

    //        Dictionary<string, object> result =
    //            DeserializeResponse(response);

    //        if (result != null &&
    //            result.ContainsKey("status") &&
    //            result["status"] != null &&
    //            result["status"].ToString() == "success")
    //        {
    //            lblMessage.CssClass = "message success";
    //            lblMessage.Text = "Person deleted successfully.";

    //            LoadRegisteredPeople();
    //        }
    //        else
    //        {
    //            ShowError("Unable to delete person: " + response);
    //        }
    //    }
    //    catch (WebException ex)
    //    {
    //        ShowError("Delete API error: " + GetWebError(ex));
    //    }
    //    catch (Exception ex)
    //    {
    //        ShowError("Delete error: " + ex.Message);
    //    }
    //}

    private string CallGetApi(string endpoint)
    {
        HttpWebRequest request =
            (HttpWebRequest)WebRequest.Create(API_URL + endpoint);

        request.Method = "GET";
        request.Accept = "application/json";
        request.Timeout = 30000;

        using (HttpWebResponse response =
            (HttpWebResponse)request.GetResponse())
        using (StreamReader reader =
            new StreamReader(response.GetResponseStream()))
        {
            return reader.ReadToEnd();
        }
    }

    private string CallPostApi(
        string endpoint,
        Dictionary<string, string> data)
    {
        JavaScriptSerializer serializer = new JavaScriptSerializer();

        string json = serializer.Serialize(data);
        byte[] bytes = Encoding.UTF8.GetBytes(json);

        HttpWebRequest request =
            (HttpWebRequest)WebRequest.Create(API_URL + endpoint);

        request.Method = "POST";
        request.ContentType = "application/json";
        request.Accept = "application/json";
        request.Timeout = 60000;
        request.ReadWriteTimeout = 60000;
        request.ContentLength = bytes.Length;

        using (Stream stream = request.GetRequestStream())
        {
            stream.Write(bytes, 0, bytes.Length);
        }

        using (HttpWebResponse response =
            (HttpWebResponse)request.GetResponse())
        using (StreamReader reader =
            new StreamReader(response.GetResponseStream()))
        {
            return reader.ReadToEnd();
        }
    }

    private Dictionary<string, object> DeserializeResponse(string response)
    {
        JavaScriptSerializer serializer = new JavaScriptSerializer();
        serializer.MaxJsonLength = Int32.MaxValue;

        return serializer.Deserialize<Dictionary<string, object>>(response);
    }

    private string GetString(
        Dictionary<string, object> data,
        string key)
    {
        if (data.ContainsKey(key) && data[key] != null)
            return data[key].ToString();

        return "";
    }

    private int GetInt(
        Dictionary<string, object> data,
        string key)
    {
        int value = 0;

        if (data.ContainsKey(key) && data[key] != null)
        {
            Int32.TryParse(data[key].ToString(), out value);
        }

        return value;
    }

    private string GetWebError(WebException ex)
    {
        if (ex.Response == null)
            return ex.Message;

        using (Stream stream = ex.Response.GetResponseStream())
        {
            if (stream == null)
                return ex.Message;

            using (StreamReader reader = new StreamReader(stream))
            {
                return reader.ReadToEnd();
            }
        }
    }

    private void TryDeleteFile(string path)
    {
        try
        {
            if (!String.IsNullOrEmpty(path) && File.Exists(path))
            {
                File.Delete(path);
            }
        }
        catch
        {
            // Do not hide the original registration error.
        }
    }

    private void ShowError(string message)
    {
        lblMessage.CssClass = "message error";
        lblMessage.Text = Server.HtmlEncode(message);
    }

    //public class PersonRow
    //{
    //    public int PersonId { get; set; }
    //    public string PersonName { get; set; }
    //    public string Designation { get; set; }
    //    public string CreatedAt { get; set; }
    //    public int MatchedPhotos { get; set; }
    //}
}
