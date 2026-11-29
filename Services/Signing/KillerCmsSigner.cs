using System;
using System.Formats.Asn1;
using System.Security.Cryptography;
using System.Security.Cryptography.Pkcs;
using System.Security.Cryptography.X509Certificates;

namespace KillerPDF.Services.Signing
{
    /// <summary>Creates detached CMS signatures with .NET cryptography.</summary>
    internal sealed class KillerCmsSigner(X509Certificate2 cert)
    {
        private static readonly Oid Sha256 = new("2.16.840.1.101.3.4.2.1");

        public string CertificateName =>
            cert.GetNameInfo(X509NameType.SimpleName, forIssuer: false) is { Length: > 0 } name
                ? name
                : cert.Subject;

        public byte[] CreateDetachedCms(ReadOnlyMemory<byte> data)
        {
            if (data.IsEmpty)
                throw new CryptographicException("The content to sign was empty.");

            var signedCms = new SignedCms(new ContentInfo(data.ToArray()), detached: true);
            var signer = new CmsSigner(cert)
            {
                DigestAlgorithm = Sha256,
                IncludeOption = X509IncludeOption.EndCertOnly,
            };

            // Supply the locally available chain explicitly; do not let CMS build an online chain.
            using var chain = new X509Chain();
            chain.ChainPolicy.DisableCertificateDownloads = true;
            chain.ChainPolicy.RevocationMode = X509RevocationMode.NoCheck;
            chain.Build(cert);
            foreach (X509ChainElement element in chain.ChainElements)
                if (!element.Certificate.RawData.AsSpan().SequenceEqual(cert.RawData))
                    signer.Certificates.Add(element.Certificate);

            // RFC 5035 defaults ESSCertIDv2 to SHA-256 and binds the certificate as a signed attribute.
            var binding = new AsnWriter(AsnEncodingRules.DER);
            binding.PushSequence();
            binding.PushSequence();
            binding.PushSequence();
            binding.WriteOctetString(SHA256.HashData(cert.RawData));
            binding.PopSequence();
            binding.PopSequence();
            binding.PopSequence();
            signer.SignedAttributes.Add(new AsnEncodedData(
                new Oid("1.2.840.113549.1.9.16.2.47"), binding.Encode()));

            // Allow a token or cloud KSP to display its PIN or confirmation prompt when required.
            signedCms.ComputeSignature(signer, silent: false);
            return signedCms.Encode();
        }
    }
}
