# Carmello's Active Directory Web Portal

A lightweight, web-based management portal for Microsoft Active Directory Domain Services (AD DS). The portal provides a modern alternative to Active Directory Users and Computers (ADUC) for routine account management for administrators, along with a self-service portal for employees.

Developed by **carmellolb**.

## Features

### Administrator Portal

* Search for Active Directory users.
* View account information and group memberships.
* Update email addresses, phone numbers, job titles, and street addresses.
* Reset user passwords and require a password change at the next logon.
* Perform routine administrative tasks without opening ADUC or using PowerShell.

### Employee Self-Service Portal

* View personal account information.
* Change account passwords.
* Upload, replace, or remove profile photos.
* Automatically sign in using Windows Authentication on properly configured domain-connected computers.

## System Requirements

**IMPORTANT:** The portal can only be installed on a Windows Server operating system with the Active Directory Domain Services (AD DS) role installed and an existing, properly configured Active Directory environment. It cannot be installed on Windows 10 or Windows 11 as a server application.

* Windows Server with AD DS installed and configured.
* Active Directory domain and forest functional levels of Windows Server 2016 or newer.
* Administrative permissions to install and configure the application.
* Internet Information Services (IIS) and the required ASP.NET Core hosting components (installer will install necessary features, roles, and components).
* A dedicated, non-administrator Active Directory service account (an existing account can be selected or a new one created during setup).
* Network connectivity between the server and client devices.

The application was developed and tested using Windows Server 2025 and Windows 11 client machines. Other supported configurations should be tested before production deployment.

Client devices only require a compatible web browser and access to the organization's internal network. They do not need to run Windows Server.

## Installation

1. Obtain the installation files from this repository or its Releases section. Run the PowerShell (or batch file if the PowerShell file doesn't work) on the Windows Server machine with AD DS configured, using administrative privileges, to combine the files into the installer.
2. If the installer doesn't run itself, double click the newly created installer to run it.
3. Enter the desired hosting URL, such as `https://portal`.
4. Enter your Active Directory domain name (for example, `example.local`) and domain distinguished name (for example, `DC=example,DC=local`).
5. Configure the dedicated service account by selecting an existing account or creating a new one.
6. Review the configuration and click **Install**.
7. Wait for the PowerShell installation script to finish. Do not close the PowerShell window while installation is in progress.
8. Once installation is complete, navigate to the configured URL in a web browser.

For Windows Authentication, you may need to add the portal URL to the **Local intranet** zone under **Internet Options > Security** on managed Windows clients. Follow your organization's browser and authentication policies.

## HTTPS and SSL Certificate Configuration

The installer automatically generates a self-signed SSL/TLS certificate for the configured portal hostname and adds it to the server's Trusted Root Certification Authorities store.

Other computers may display a certificate warning when accessing the portal because they do not yet trust this certificate. To establish trust, export the public certificate from the server where the portal is installed and import it into the trusted root certificate store on client machines.

### Export the certificate from the server

1. On the server where the portal is installed, open the Start menu and search for **Manage computer certificates**, or run `certlm.msc`.
2. Expand **Trusted Root Certification Authorities > Certificates**.
3. Locate the certificate matching the hostname configured during installation.
4. Right-click the certificate and select **All Tasks > Export**.
5. Follow the Certificate Export Wizard. If prompted, select **No, do not export the private key**.
6. Select a DER-encoded or Base-64 encoded X.509 certificate (`.cer`).
7. Choose a location and finish the export.

### Import the certificate on other Windows computers

1. Securely transfer the exported `.cer` file to the client computer.
2. Verify that the certificate is the correct one from your server.
3. Open **Manage computer certificates** (`certlm.msc`) with administrative privileges.
4. Navigate to **Trusted Root Certification Authorities > Certificates**.
5. Right-click the Certificates folder and select **All Tasks > Import**.
6. Select the exported certificate and complete the wizard, ensuring it is placed in **Trusted Root Certification Authorities**.
7. Reopen the browser and navigate to the portal using the hostname configured during installation.

For domain-joined computers, administrators can also distribute the public certificate centrally using Group Policy under:

`Computer Configuration > Policies > Windows Settings > Security Settings > Public Key Policies > Trusted Root Certification Authorities`

**Notes:**

* Never distribute the certificate's private key to client computers.
* The URL must match a hostname covered by the certificate, and the certificate must be valid and trusted.
* Do not bypass browser certificate warnings in production deployments. For production deployments, consider using a certificate issued by your organization's trusted certificate authority instead.

## Using the Portal

Navigate to the hosting URL configured during installation. The homepage provides separate login options for employees and administrators.

### Administrators

Select the administrator portal, authenticate, and search for the desired user's network username. From the user information page, select **Edit User** to update supported attributes or reset the user's password. Changes to administrator accounts are restricted for security reasons - only standard accounts can be managed as of this release.

### Employees

Select the employee portal to view your account details, manage your profile photo, or change your password. To change your password, enter your current password, your new password, and confirmation of the new password.

## Customizing the Contact Support Link

The shared homepage that provides access to both portals includes a **Contact Support** button. By default, this link is not configured for your organization.

To customize it:

1. On the server, navigate to the default installation directory:

```text
   C:\\inetpub\\wwwroot\\ADPortal
   ```

2. Open `index.html` in Notepad or another text editor with the necessary permissions.
3. Locate the Contact Support link near the bottom of the HTML file. Look for the `Email@YourDomain` placeholder.
4. Replace the placeholder with your organization's support email address, keeping the `mailto:` prefix.

```html
   href="mailto:support@example.com"
   ```

Alternatively, replace the entire `mailto:` destination with a support website URL:

```html
   href="https://support.example.com"
   ```

5. Save the file and refresh the portal homepage to verify the link works.

## Security

The portal is designed for use on an organization's internal network (intranet), not for direct exposure to the public internet.

Security measures implemented in the project include:

* Windows Authentication and restricted administrator access.
* HTTPS encryption for browser traffic.
* LDAP input validation and escaping to reduce injection risks.
* A least-privilege service account with limited directory permissions.
* Separate IIS application pools for the frontend and backend API.
* Service account credentials stored outside the application configuration files using server environment variables.

Keep Windows Server and all application dependencies updated. Review directory permissions, protect service account credentials, and perform independent security testing before deploying the portal in a production environment.

## Performance

During capstone testing, the portal completed common tasks faster than the comparable tools tested in a virtual Active Directory environment.

|Task|This portal|ADUC|ADManager Plus|ADWeb|Hosting Controller|
|-|-:|-:|-:|-:|-:|
|Reset a user's password|18 sec|52 sec|73 sec|37 sec|N/A|
|Update three contact fields|22 sec|68 sec|85 sec|46 sec|N/A|
|Update a profile photo (self-service)|17 sec|N/A|N/A|N/A|26 sec|

N/A indicates that the task was not benchmarked using that tool. These are observed results from the test environment, not guaranteed performance figures for every deployment.

## Current Limitations and Future Development

The portal is intended to complement, rather than replace, traditional Active Directory management tools. Potential future features include:

* Multi-factor authentication (MFA) / 2-factor authentication (2FA).
* Creating and deleting new users.
* Adding and removing group memberships.
* Browsing users and organizational units through a list or tree view.
* More

## Technologies Used

* Microsoft Active Directory Domain Services
* Windows Server and IIS
* ASP.NET Core
* HTML-based web interface
* PowerShell installation scripts
* Inno Setup installation wizard

## Author

**carmellolb**

