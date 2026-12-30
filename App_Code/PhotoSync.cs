
using System;
using System.IO;
using System.Net;
using System.Text;

public class PhotoSync
{
    public static void SyncArchive()
    {
        CallApi("http://127.0.0.1:5006/scan-archive");
        CallApi("http://127.0.0.1:5006/sync-deleted-photos");
    }

    private static void CallApi(string url)
    {
        HttpWebRequest request =
            (HttpWebRequest)WebRequest.Create(url);

        request.Method = "POST";
        request.ContentType = "application/json";
        request.Timeout = 300000;
        request.ReadWriteTimeout = 300000;

        byte[] data = Encoding.UTF8.GetBytes("{}");
        request.ContentLength = data.Length;

        using (Stream stream = request.GetRequestStream())
        {
            stream.Write(data, 0, data.Length);
        }

        using (HttpWebResponse response =
            (HttpWebResponse)request.GetResponse())
        using (StreamReader reader =
            new StreamReader(response.GetResponseStream()))
        {
            string result = reader.ReadToEnd();

            if ((int)response.StatusCode < 200 ||
                (int)response.StatusCode >= 300)
            {
                throw new Exception(result);
            }
        }
    }
}
