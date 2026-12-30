
<%@ Page Language="C#" AutoEventWireup="true"
    CodeFile="FaceSearch.aspx.cs"
    Inherits="SmartPhotoGallery.FaceSearchPage" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Person Photo Search</title>

    <link href="Content/site.css" rel="stylesheet" />

    <style>
/*
        .viewer-toolbar {
    position: absolute;
    top: 15px;
    right: 20px;
    display: flex;
    align-items: center;
    gap: 10px;
    z-index: 2;
}

.viewer-bottom {
    position: absolute;
    bottom: 20px;
    left: 50%;
    transform: translateX(-50%);
    display: flex;
    align-items: center;
    gap: 8px;
    padding: 10px 14px;
    background: rgba(25, 25, 25, 0.9);
    border: 1px solid #444;
    border-radius: 10px;
    z-index: 2;
}

.viewer-button {
    background: #303030;
    color: white;
    border: 1px solid #555;
    border-radius: 6px;
    padding: 9px 13px;
    cursor: pointer;
    font-size: 14px;
    white-space: nowrap;
}

.viewer-button:hover {
    background: #505050;
}

#photoCounter {
    color: white;
    background: rgba(25, 25, 25, 0.85);
    padding: 9px 13px;
    border-radius: 6px;
}

.viewer-nav {
    position: absolute;
    top: 50%;
    transform: translateY(-50%);
    background: rgba(40, 40, 40, 0.8);
    color: white;
    border: 1px solid #666;
    border-radius: 50%;
    width: 45px;
    height: 45px;
    font-size: 24px;
    cursor: pointer;
    z-index: 2;
}

.viewer-prev {
    left: 20px;
}

.viewer-next {
    right: 20px;
}

@media (max-width: 600px) {
    .viewer-bottom {
        width: calc(100% - 20px);
        justify-content: center;
        flex-wrap: wrap;
        bottom: 10px;
        gap: 5px;
    }

    .viewer-button {
        padding: 8px 10px;
        font-size: 12px;
    }
}*/


        .search-box {
            display: flex;
            gap: 10px;
            margin: 25px 0;
            max-width: 650px;
        }

        .search-input {
            flex: 1;
            padding: 12px;
            border: 1px solid #ccc;
            border-radius: 5px;
            font-size: 16px;
        }

        .search-button {
            padding: 12px 25px;
            background: #193b60;
            color: white;
            border: none;
            border-radius: 5px;
            cursor: pointer;
        }

        .status {
            display: block;
            margin: 15px 0;
            color: #333;
        }

        .photo-grid {
            display: grid;
            grid-template-columns:
                repeat(auto-fill, minmax(220px, 1fr));
            gap: 20px;
            margin-top: 20px;
        }

        .photo-card {
            background: white;
            border-radius: 8px;
            padding: 12px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.12);
        }

        .photo-card img {
            width: 100%;
            height: 190px;
            object-fit: cover;
            border-radius: 5px;
        }

        .photo-info {
            margin-top: 10px;
            font-size: 14px;
            line-height: 1.7;
        }

        .photo-name {
            font-weight: 600;
            color: #193b60;
            word-break: break-word;
        }


        /* Clickable search photographs */
.search-photo {
    cursor: pointer;
    transition: transform 0.2s ease;
}

.search-photo:hover {
    transform: scale(1.02);
}

/* Full-screen photo viewer */
/*.photo-viewer {
    display: none;
    position: fixed;
    z-index: 99999;
    inset: 0;
    width: 100%;
    height: 100%;
    background: #101010;
    align-items: center;
    justify-content: center;
}*/

/*.photo-viewer {
    display: none;
    position: fixed;
    z-index: 99999;
    inset: 0;
    width: 100%;
    height: 100%;
    background: #000;
    align-items: center;
    justify-content: center;
    overflow: hidden;
}*/


.photo-viewer {
    display: none;
    position: fixed;
    z-index: 99999;
    inset: 0;
    width: 100%;
    height: 100%;
    background: #101010;
    align-items: center;
    justify-content: center;
}

/* Main image */
.viewer-image {
    max-width: 95%;
    max-height: 88%;
    object-fit: contain;
    transition: transform 0.2s ease;
    user-select: none;
}

/*.viewer-image {
    width: 100%;
    height: 100%;
    max-width: 100%;
    max-height: 100%;
    object-fit: contain;
    transition: transform 0.2s ease;
    user-select: none;
}*/

/* Top toolbar */
.viewer-toolbar {
    position: absolute;
    top: 15px;
    right: 20px;
    display: flex;
    align-items: center;
    gap: 10px;
    z-index: 2;
}

.viewer-bottom {
    position: absolute;
    bottom: 20px;
    left: 50%;
    transform: translateX(-50%);
    display: flex;
    align-items: center;
    gap: 8px;
    padding: 10px 14px;
    background: rgba(25, 25, 25, 0.9);
    border: 1px solid #444;
    border-radius: 10px;
    z-index: 2;
}

.viewer-button {
    background: #303030;
    color: white;
    border: 1px solid #555;
    border-radius: 6px;
    padding: 9px 13px;
    cursor: pointer;
    font-size: 14px;
    white-space: nowrap;
}

.viewer-button:hover {
    background: #505050;
}

#photoCounter {
    color: white;
    background: rgba(25, 25, 25, 0.85);
    padding: 9px 13px;
    border-radius: 6px;
}

.viewer-nav {
    position: absolute;
    top: 50%;
    transform: translateY(-50%);
    background: rgba(40, 40, 40, 0.8);
    color: white;
    border: 1px solid #666;
    border-radius: 50%;
    width: 45px;
    height: 45px;
    font-size: 24px;
    cursor: pointer;
    z-index: 2;
}

.viewer-prev {
    left: 20px;
}

.viewer-next {
    right: 20px;
}

@media (max-width: 600px) {
    .viewer-bottom {
        width: calc(100% - 20px);
        justify-content: center;
        flex-wrap: wrap;
        bottom: 10px;
        gap: 5px;
    }

    .viewer-button {
        padding: 8px 10px;
        font-size: 12px;
    }
}
    </style>
</head>

<body>

<form id="form1" runat="server">

    <div class="top">
        <a href="Default.aspx">Home</a>
        <h1>Person Photo Search</h1>
    </div>

    <div class="wrap">

        <h2>Search Photos by Person</h2>

        <p>
            Enter a person's name or designation
            to find matching photographs.
        </p>

        <div class="search-box">

            <asp:TextBox
                ID="txtSearch"
                runat="server"
                CssClass="search-input"
                placeholder="Enter person name or designation">
            </asp:TextBox>

            <asp:Button
                ID="btnSearch"
                runat="server"
                Text="Search"
                CssClass="search-button"
                OnClick="btnSearch_Click" />

        </div>

        <asp:Label
            ID="lblStatus"
            runat="server"
            CssClass="status">
        </asp:Label>

        <asp:Panel
            ID="pnlResults"
            runat="server"
            Visible="false">

            <div class="photo-grid">

                <asp:Repeater
                    ID="rptResults"
                    runat="server">

                    <ItemTemplate>

                        <div class="photo-card">

                            <%--<a href='<%#: Eval("ImageUrl") %>'
                               target="_blank">

                                <img
                                    src='<%#: Eval("ImageUrl") %>'
                                    alt="Matching photograph" />

                            </a>--%>

                            <img
    src='<%#: Eval("ImageUrl") %>'
    alt="Matching photograph"
    class="search-photo"
    onclick="openPhotoViewer(this)" />

                            <div class="photo-info">

                                <%--<div class="photo-name">
                                    <%#: Eval("FileName") %>
                                </div>--%>

                                Year:
                                <%#: Eval("YearName") %>
                                <br />

                                Event:
                                <%#: Eval("EventName") %>

                            </div>

                        </div>

                    </ItemTemplate>

                </asp:Repeater>

            </div>

        </asp:Panel>

        <!-- Full Screen Photo Viewer -->
<div id="photoViewer" class="photo-viewer">

    <!-- Top Toolbar -->
    <div class="viewer-toolbar">

        <span id="photoCounter">1 / 1</span>

        <button type="button"
            class="viewer-button"
            onclick="downloadCurrentPhoto()">
            Download
        </button>

        <button type="button"
            class="viewer-button"
            onclick="closePhotoViewer()">
            ✕ Close
        </button>

    </div>

    <!-- Previous Button -->
    <button type="button"
        class="viewer-nav viewer-prev"
        onclick="previousPhoto()">
        &#10094;
    </button>

    <!-- Main Image -->
    <img id="viewerImage"
        class="viewer-image"
        src=""
        alt="Full size photograph" />

    <!-- Next Button -->
    <button type="button"
        class="viewer-nav viewer-next"
        onclick="nextPhoto()">
        &#10095;
    </button>

    <!-- Bottom Toolbar -->
    <div class="viewer-bottom">

        <button type="button"
            class="viewer-button"
            onclick="zoomOut()">
            − Zoom
        </button>

        <button type="button"
            class="viewer-button"
            onclick="zoomIn()">
            + Zoom
        </button>

        <button type="button"
            class="viewer-button"
            onclick="resetZoom()">
            Fit to Screen
        </button>

        <button type="button"
            class="viewer-button"
            onclick="rotatePhoto()">
            Rotate
        </button>

    </div>

</div>

    </div>


    <script type="text/javascript">

    var searchPhotos = [];
    var currentPhotoIndex = 0;
    var currentZoom = 1;
    var currentRotation = 0;

    // Collect photographs from current search results
    function collectSearchPhotos() {

        searchPhotos = [];

        var images = document.querySelectorAll(".search-photo");

        for (var i = 0; i < images.length; i++) {
            searchPhotos.push(images[i].src);
        }
    }

    // Open viewer
    function openPhotoViewer(image) {

        collectSearchPhotos();

        currentPhotoIndex = searchPhotos.indexOf(image.src);

        if (currentPhotoIndex < 0) {
            currentPhotoIndex = 0;
        }

        currentZoom = 1;
        currentRotation = 0;

        showCurrentPhoto();

        var viewer = document.getElementById("photoViewer");

        viewer.style.display = "flex";

        // Enter browser fullscreen
        if (viewer.requestFullscreen) {
            viewer.requestFullscreen().catch(function () { });
        }
    }

    // Display selected photograph
    function showCurrentPhoto() {

        if (searchPhotos.length === 0) {
            return;
        }

        var image = document.getElementById("viewerImage");

        image.src = searchPhotos[currentPhotoIndex];

        currentZoom = 1;
        currentRotation = 0;

        updateImageTransform();

        document.getElementById("photoCounter").innerText =
            (currentPhotoIndex + 1) + " / " + searchPhotos.length;

        document.querySelector(".viewer-prev").style.display =
            searchPhotos.length > 1 ? "block" : "none";

        document.querySelector(".viewer-next").style.display =
            searchPhotos.length > 1 ? "block" : "none";
    }

    // Previous photograph
    function previousPhoto() {

        if (currentPhotoIndex > 0) {
            currentPhotoIndex--;
            showCurrentPhoto();
        }
    }

    // Next photograph
    function nextPhoto() {

        if (currentPhotoIndex < searchPhotos.length - 1) {
            currentPhotoIndex++;
            showCurrentPhoto();
        }
    }

    // Zoom in
    function zoomIn() {

        currentZoom += 0.2;

        if (currentZoom > 5) {
            currentZoom = 5;
        }

        updateImageTransform();
    }

    // Zoom out
    function zoomOut() {

        currentZoom -= 0.2;

        if (currentZoom < 0.2) {
            currentZoom = 0.2;
        }

        updateImageTransform();
    }

    // Reset zoom
    function resetZoom() {

        currentZoom = 1;
        currentRotation = 0;

        updateImageTransform();
    }

    // Rotate photograph
    function rotatePhoto() {

        currentRotation += 90;

        updateImageTransform();
    }

    // Apply zoom and rotation
    function updateImageTransform() {

        document.getElementById("viewerImage").style.transform =
            "scale(" + currentZoom + ") rotate(" + currentRotation + "deg)";
    }

    // Download current photograph
    function downloadCurrentPhoto() {

        if (searchPhotos.length === 0) {
            return;
        }

        var link = document.createElement("a");

        link.href = searchPhotos[currentPhotoIndex];
        link.download = "";

        document.body.appendChild(link);
        link.click();
        document.body.removeChild(link);
    }

    // Close viewer
    function closePhotoViewer() {

        var viewer = document.getElementById("photoViewer");

        if (document.fullscreenElement) {
            document.exitFullscreen();
        }

        viewer.style.display = "none";
    }

    // Keyboard controls
    document.addEventListener("keydown", function (event) {

        var viewer = document.getElementById("photoViewer");

        if (viewer.style.display !== "flex") {
            return;
        }

        if (event.key === "ArrowRight") {
            nextPhoto();
        }
        else if (event.key === "ArrowLeft") {
            previousPhoto();
        }
        else if (event.key === "Escape") {
            closePhotoViewer();
        }
        else if (event.key === "+" || event.key === "=") {
            zoomIn();
        }
        else if (event.key === "-") {
            zoomOut();
        }

    });

    // Mouse wheel zoom
    document.getElementById("photoViewer").addEventListener(
        "wheel",
        function (event) {

            event.preventDefault();

            if (event.deltaY < 0) {
                zoomIn();
            }
            else {
                zoomOut();
            }

        },
        { passive: false }
    );

</script>

</form>

</body>
</html>
