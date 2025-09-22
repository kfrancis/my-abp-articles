<!---
title: "Professional Email Delivery for ABP Applications with Postmark Integration"
author: "Kori Francis"
date: "2025-09-22"
tags: ["ABP Framework", "Postmark", "Email", "Transactional Email", "Templates", "Integration"]
difficulty: "Intermediate"
abp_version: "8.0+"
dotnet_version: ".NET 8+"
article_type: "Tutorial"
estimated_read_time: "12 minutes"
--->

# Professional Email Delivery for ABP Applications with Postmark Integration 📧

> **TL;DR**: Learn how to integrate Postmark - a premium transactional email service - into your ABP applications using the CommunityAbp.Emailing.Postmark module. Get superior deliverability, beautiful templates, and detailed analytics while maintaining ABP's standard email sending interface.

## Introduction

Email delivery is critical for any modern application, yet many developers struggle with poor deliverability, spam issues, and complex template management. While services like SendGrid dominate the market through volume, Postmark has carved out a reputation as the **developer-friendly choice** for transactional emails with exceptional deliverability rates.

In this article, you'll discover how to integrate Postmark into your ABP applications using a community-built module that leverages ABP's ExtraProperties system for advanced templating capabilities. You'll learn why Postmark might be a better choice than alternatives, and how to implement professional email delivery with minimal code changes.

## What is Postmark?

[Postmark](https://postmarkapp.com/) is a transactional email delivery service built specifically for developers and product teams. Postmark provides a full 45 days of both message events and full content rendering to all accounts at no charge by default, unlike many competitors that charge extra for extended logging.

### Key Postmark Advantages

**Superior Deliverability**: They achieved a remarkable delivery rate of 93.8%! One of the highest we have ever seen. Postmark consistently outperforms competitors in inbox placement.

**Developer Experience**: Trying out @postmarkapp for my next react app blog and wow they have much better dev. experience than @SendGrid. Very clear & step-by-step.

**Speed**: Password reset emails delivered by @postmarkapp arrive in gmail in 1 second (vs 64 seconds for SendGrid)

**Focus on Transactional Email**: Unlike SendGrid which tries to be everything to everyone, Postmark specializes exclusively in transactional emails (password resets, confirmations, receipts, notifications).

## Postmark vs. Popular Alternatives

| Feature | Postmark | SendGrid | Mailgun | Amazon SES |
|---------|----------|----------|---------|------------|
| **Primary Focus** | Transactional only | Marketing + Transactional | Mixed | Infrastructure service |
| **Deliverability** | 93.8% | Variable | Mixed reviews | Depends on configuration |
| **Developer Experience** | Excellent | Complex | Good | Technical |
| **Setup Complexity** | Simple | Moderate | Moderate | Complex |
| **Template Editor** | Built-in + API | Built-in | Limited | None |
| **Log Retention** | 45 days free | 3 days (30 days paid) | 3 days | Manual setup |
| **Support Quality** | Consistently excellent | Variable by plan | Mixed | Enterprise only |
| **Pricing (10K emails)** | $15/month | ~$15/month | $35/month | ~$1/month* |

*Amazon SES requires additional infrastructure costs

### Why Choose Postmark?

Issues with missing emails and inconsistent deliverability results are the main reasons why senders are moving away from Mailgun—and we're proud to see that those who switch to Postmark see better, more reliable delivery.

Choose Postmark when you need:
- **Reliable transactional emails** that consistently reach inboxes
- **Developer-friendly APIs** with excellent documentation  
- **Built-in template management** without external tools
- **Superior support** that actually helps solve problems
- **Detailed analytics** without additional cost

## Prerequisites

Before implementing Postmark in your ABP application:

- [ ] ABP Framework 8.0+ application
- [ ] .NET 8+ SDK  
- [ ] [Postmark account](https://postmarkapp.com/) with API key
- [ ] Basic understanding of ABP's email system
- [ ] (Optional) Postmark templates created

## The CommunityAbp.Emailing.Postmark Module

The [CommunityAbp.Emailing.Postmark](https://github.com/Clinical-Support-Systems/CommunityAbp.Emailing.Postmark) module provides seamless integration between ABP Framework and Postmark, extending ABP's standard `IEmailSender` interface while adding support for advanced features like templated emails.

### Key Features

- **Drop-in replacement** for ABP's default email sender
- **Template support** using Postmark's powerful template system
- **ExtraProperties integration** for passing complex template data
- **Automatic fallback** when Postmark is disabled
- **Full compatibility** with existing ABP email code

## Installation and Setup

### Step 1: Install the NuGet Package

Install the module into your ABP Domain project:

```bash
Install-Package CommunityAbp.Emailing.Postmark
```

Or using the .NET CLI:

```bash
dotnet add package CommunityAbp.Emailing.Postmark
```

### Step 2: Add Module Dependency

Add the module dependency to your Domain module:

```csharp
[DependsOn(typeof(AbpPostmarkModule))]
public class YourProjectDomainModule : AbpModule
{
    public override void ConfigureServices(ServiceConfigurationContext context)
    {
        var configuration = context.Services.GetConfiguration();
        
        // Configure Postmark options
        Configure<AbpPostmarkOptions>(options =>
        {
            options.UsePostmark = configuration.GetValue("Postmark:Enabled", false);
            options.ApiKey = configuration.GetValue("Postmark:ApiKey", string.Empty);
        });
    }
}
```

### Step 3: Configuration

Add Postmark configuration to your `appsettings.json`:

```json
{
  "Postmark": {
    "Enabled": true,
    "ApiKey": "your-postmark-server-api-token-here"
  }
}
```

**Security Note**: Store your API key securely using:
- Azure Key Vault for production
- User Secrets for development
- Environment variables for containers

```bash
# Development with User Secrets
dotnet user-secrets set "Postmark:ApiKey" "your-api-key-here"
```

## Basic Usage

The beauty of this integration is that it requires **zero changes** to your existing email code. The module transparently replaces ABP's default email sender:

```csharp
// Your existing ABP email code continues to work unchanged
public class OrderService : ApplicationService
{
    private readonly IEmailSender _emailSender;
    
    public OrderService(IEmailSender emailSender)
    {
        _emailSender = emailSender;
    }
    
    public async Task SendOrderConfirmationAsync(Order order)
    {
        // This automatically uses Postmark when enabled
        await _emailSender.SendAsync(
            to: order.CustomerEmail,
            subject: "Order Confirmation #" + order.OrderNumber,
            body: BuildOrderEmailBody(order)
        );
    }
}
```

## Advanced Usage: Postmark Templates

Postmark's real power comes from its template system. Templates allow you to:
- **Separate design from code** - Designers manage templates in Postmark's editor
- **Consistent branding** - Reuse layouts across all emails
- **Dynamic content** - Inject variables and complex objects
- **A/B testing** - Test different template versions
- **Localization** - Create templates for different languages

### Understanding Postmark Templates

Postmark templates use a simple variable syntax:
```html
<!-- Template HTML -->
<h1>Welcome, {{name}}!</h1>
<p>Your order #{{order.number}} for {{order.total}} has been confirmed.</p>
<p>Shipping to: {{customer.address.street}}, {{customer.address.city}}</p>
```

Templates support:
- **Simple variables**: `{{name}}`, `{{email}}`
- **Nested objects**: `{{order.total}}`, `{{customer.address.city}}`  
- **Arrays**: `{{#each items}}{{name}} - {{price}}{{/each}}`
- **Conditionals**: `{{#if isVip}}VIP benefits apply{{/if}}`

### Creating Templates

You can create templates via:

1. **Postmark Dashboard** - Visual editor with preview
2. **API** - Programmatic template management
3. **Template Management** - Version control and deployment

Here's a sample welcome email template:

```json
{
  "Name": "User Welcome",
  "Subject": "Welcome to {{company_name}}, {{user_name}}!",
  "HtmlBody": "
    <h1>Welcome {{user_name}}!</h1>
    <p>Thanks for joining {{company_name}}. Get started:</p>
    <ol>
      <li><a href='{{setup_url}}'>Complete your profile</a></li>
      <li><a href='{{docs_url}}'>Read our getting started guide</a></li>
      <li><a href='{{support_url}}'>Contact support if you need help</a></li>
    </ol>
  ",
  "TextBody": "
    Welcome {{user_name}}!
    
    Thanks for joining {{company_name}}. Get started:
    1. Complete your profile: {{setup_url}}
    2. Read our guide: {{docs_url}}  
    3. Contact support: {{support_url}}
  ",
  "TemplateType": "Standard"
}
```

## Using Templates with ABP ExtraProperties

The module leverages ABP's `ExtraProperties` system to pass template data to Postmark. This approach maintains clean separation between your business logic and email templates.

### Step 1: Create Template Model

```csharp
public class WelcomeEmailService : ApplicationService
{
    private readonly IEmailSender _emailSender;
    
    public WelcomeEmailService(IEmailSender emailSender)
    {
        _emailSender = emailSender;
    }
    
    public async Task SendWelcomeEmailAsync(User user, string companyName)
    {
        // Build template model with all required data
        var templateModel = new Dictionary<string, object?>
        {
            { "user_name", user.Name },
            { "user_email", user.Email },
            { "company_name", companyName },
            { "setup_url", "https://yourapp.com/setup" },
            { "docs_url", "https://yourapp.com/docs" },
            { "support_url", "https://yourapp.com/support" },
            { "account_created_date", user.CreationTime.ToString("MMMM dd, yyyy") }
        };
        
        // Create ExtraProperties with template information
        var extraProperties = new Dictionary<string, object?>
        {
            { AbpPostmarkConsts.PostmarkTemplateId, 34989179L }, // Your template ID
            { AbpPostmarkConsts.TemplateModel, templateModel }
        };
        
        // Send using template - subject and body are ignored when using templates
        await _emailSender.SendAsync(
            to: user.Email,
            subject: null, // Template defines subject
            body: null,    // Template defines body
            additionalEmailSendingArgs: new AdditionalEmailSendingArgs
            {
                ExtraProperties = new ExtraPropertyDictionary(extraProperties)
            }
        );
    }
}
```

### Step 2: Complex Template Data

For more complex scenarios, you can pass nested objects and arrays:

```csharp
public async Task SendOrderSummaryAsync(Order order)
{
    var templateModel = new Dictionary<string, object?>
    {
        { "order_number", order.Number },
        { "order_date", order.CreationTime.ToString("MMMM dd, yyyy") },
        { "total_amount", order.TotalAmount.ToString("C") },
        { "customer", new {
            name = order.Customer.Name,
            email = order.Customer.Email,
            address = new {
                street = order.ShippingAddress.Street,
                city = order.ShippingAddress.City,
                state = order.ShippingAddress.State,
                zip = order.ShippingAddress.ZipCode
            }
        }},
        { "items", order.Items.Select(item => new {
            name = item.Product.Name,
            quantity = item.Quantity,
            price = item.UnitPrice.ToString("C"),
            total = (item.Quantity * item.UnitPrice).ToString("C")
        }).ToList() },
        { "shipping_method", order.ShippingMethod },
        { "tracking_url", $"https://shipping.com/track/{order.TrackingNumber}" }
    };
    
    var extraProperties = new Dictionary<string, object?>
    {
        { AbpPostmarkConsts.PostmarkTemplateId, 87654321L }, // Order summary template
        { AbpPostmarkConsts.TemplateModel, templateModel }
    };
    
    await _emailSender.SendAsync(
        to: order.Customer.Email,
        subject: null,
        body: null,
        additionalEmailSendingArgs: new AdditionalEmailSendingArgs
        {
            ExtraProperties = new ExtraPropertyDictionary(extraProperties)
        }
    );
}
```

### Template ID vs. Template Alias

You can reference templates by ID or alias:

```csharp
// Using Template ID (numeric)
{ AbpPostmarkConsts.PostmarkTemplateId, 34989179L }

// Using Template Alias (string) - more maintainable
{ AbpPostmarkConsts.PostmarkTemplateAlias, "welcome-email-v2" }
```

**Best Practice**: Use template aliases in code for better maintainability. Template IDs change when you create new template versions, but aliases remain constant.

## Real-World Implementation Example

### E-Commerce Order Confirmation System

Here's a complete example of a professional order confirmation system:

```csharp
public class OrderEmailService : DomainService
{
    private readonly IEmailSender _emailSender;
    private readonly IRepository<Order, Guid> _orderRepository;
    private readonly ISettingProvider _settingProvider;
    
    public OrderEmailService(
        IEmailSender emailSender,
        IRepository<Order, Guid> orderRepository,
        ISettingProvider settingProvider)
    {
        _emailSender = emailSender;
        _orderRepository = orderRepository;
        _settingProvider = settingProvider;
    }
    
    public async Task SendOrderConfirmationAsync(Guid orderId)
    {
        var order = await _orderRepository.GetAsync(orderId, includeDetails: true);
        var companyInfo = await GetCompanyInfoAsync();
        
        var templateModel = new Dictionary<string, object?>
        {
            // Order details
            { "order_number", order.Number },
            { "order_date", order.CreationTime.ToString("MMMM dd, yyyy") },
            { "subtotal", order.SubtotalAmount.ToString("C") },
            { "tax_amount", order.TaxAmount.ToString("C") },
            { "shipping_cost", order.ShippingCost.ToString("C") },
            { "total_amount", order.TotalAmount.ToString("C") },
            
            // Customer information
            { "customer_name", order.Customer.FullName },
            { "customer_email", order.Customer.Email },
            
            // Shipping details
            { "shipping_address", new {
                name = order.ShippingAddress.FullName,
                street1 = order.ShippingAddress.Street,
                street2 = order.ShippingAddress.Street2,
                city = order.ShippingAddress.City,
                state = order.ShippingAddress.State,
                zip = order.ShippingAddress.ZipCode,
                country = order.ShippingAddress.Country
            }},
            
            // Order items
            { "items", order.Items.Select(item => new {
                name = item.Product.Name,
                sku = item.Product.Sku,
                quantity = item.Quantity,
                unit_price = item.UnitPrice.ToString("C"),
                total_price = (item.Quantity * item.UnitPrice).ToString("C"),
                image_url = item.Product.ImageUrl
            }).ToList() },
            
            // Company information
            { "company_name", companyInfo.Name },
            { "company_address", companyInfo.Address },
            { "support_email", companyInfo.SupportEmail },
            { "support_phone", companyInfo.SupportPhone },
            
            // Action URLs
            { "order_status_url", $"{companyInfo.BaseUrl}/orders/{order.Number}" },
            { "account_url", $"{companyInfo.BaseUrl}/account" },
            
            // Estimated delivery
            { "estimated_delivery", order.EstimatedDeliveryDate?.ToString("MMMM dd, yyyy") }
        };
        
        var extraProperties = new Dictionary<string, object?>
        {
            { AbpPostmarkConsts.PostmarkTemplateAlias, "order-confirmation" },
            { AbpPostmarkConsts.TemplateModel, templateModel }
        };
        
        await _emailSender.SendAsync(
            to: order.Customer.Email,
            subject: null, // Template defines: "Order Confirmation #{{order_number}}"
            body: null,
            additionalEmailSendingArgs: new AdditionalEmailSendingArgs
            {
                ExtraProperties = new ExtraPropertyDictionary(extraProperties)
            }
        );
    }
    
    private async Task<CompanyInfo> GetCompanyInfoAsync()
    {
        return new CompanyInfo
        {
            Name = await _settingProvider.GetOrNullAsync("Company.Name"),
            Address = await _settingProvider.GetOrNullAsync("Company.Address"),
            SupportEmail = await _settingProvider.GetOrNullAsync("Company.SupportEmail"),
            SupportPhone = await _settingProvider.GetOrNullAsync("Company.SupportPhone"),
            BaseUrl = await _settingProvider.GetOrNullAsync("Company.BaseUrl")
        };
    }
}
```

## Integration with ABP Features

### Multi-Tenancy Support

The module automatically handles multi-tenancy:

```csharp
public class TenantEmailService : ApplicationService
{
    public async Task SendTenantWelcomeAsync(Tenant tenant, User user)
    {
        var templateModel = new Dictionary<string, object?>
        {
            { "user_name", user.Name },
            { "tenant_name", tenant.Name },
            { "tenant_url", $"https://{tenant.Name}.yourapp.com" }
        };
        
        // Template automatically uses tenant-specific settings
        await _emailSender.SendAsync(
            to: user.Email,
            subject: null,
            body: null,
            additionalEmailSendingArgs: new AdditionalEmailSendingArgs
            {
                ExtraProperties = new ExtraPropertyDictionary(new Dictionary<string, object?>
                {
                    { AbpPostmarkConsts.PostmarkTemplateAlias, "tenant-welcome" },
                    { AbpPostmarkConsts.TemplateModel, templateModel }
                })
            }
        );
    }
}
```

### Background Jobs Integration

For high-volume email sending, integrate with ABP's background job system:

```csharp
public class SendTemplatedEmailJob : AsyncBackgroundJob<SendTemplatedEmailArgs>, ITransientDependency
{
    private readonly IEmailSender _emailSender;
    
    public SendTemplatedEmailJob(IEmailSender emailSender)
    {
        _emailSender = emailSender;
    }
    
    public override async Task ExecuteAsync(SendTemplatedEmailArgs args)
    {
        var extraProperties = new Dictionary<string, object?>
        {
            { AbpPostmarkConsts.PostmarkTemplateAlias, args.TemplateAlias },
            { AbpPostmarkConsts.TemplateModel, args.TemplateModel }
        };
        
        await _emailSender.SendAsync(
            to: args.ToEmail,
            subject: null,
            body: null,
            additionalEmailSendingArgs: new AdditionalEmailSendingArgs
            {
                ExtraProperties = new ExtraPropertyDictionary(extraProperties)
            }
        );
    }
}

// Usage
public class OrderService : ApplicationService
{
    private readonly IBackgroundJobManager _backgroundJobManager;
    
    public async Task CompleteOrderAsync(Guid orderId)
    {
        // Process order...
        
        // Queue email to be sent in background
        await _backgroundJobManager.EnqueueAsync(new SendTemplatedEmailArgs
        {
            ToEmail = order.Customer.Email,
            TemplateAlias = "order-confirmation",
            TemplateModel = BuildOrderTemplateModel(order)
        });
    }
}
```

## Configuration Options

### Advanced Configuration

```csharp
Configure<AbpPostmarkOptions>(options =>
{
    options.UsePostmark = true;
    options.ApiKey = configuration["Postmark:ApiKey"];
    
    // Optional: Configure additional Postmark client options
    options.PostmarkClientOptions = new PostmarkClientOptions
    {
        ApiToken = configuration["Postmark:ApiKey"],
        RequestTimeout = TimeSpan.FromSeconds(30),
        ApiUrl = "https://api.postmarkapp.com/" // Default value
    };
});
```

### Environment-Specific Settings

```json
{
  "Postmark": {
    "Enabled": true,
    "ApiKey": "your-production-api-key"
  }
}
```

```json
// appsettings.Development.json
{
  "Postmark": {
    "Enabled": false,  // Use SMTP for development
    "ApiKey": "your-test-api-key"
  }
}
```

## Testing and Development

### Local Testing with Papercut

For local development without sending real emails, use [Papercut SMTP](https://github.com/ChangemakerStudios/Papercut-SMTP):

```json
// appsettings.Development.json
{
  "Postmark": {
    "Enabled": false  // Falls back to ABP's SMTP sender
  },
  "Settings": {
    "Abp.Mailing.Smtp.Host": "localhost",
    "Abp.Mailing.Smtp.Port": "25",
    "Abp.Mailing.DefaultFromAddress": "noreply@yourapp.com"
  }
}
```

### Postmark Sandbox Mode

Postmark provides a sandbox mode for testing:

```csharp
Configure<AbpPostmarkOptions>(options =>
{
    options.ApiKey = "POSTMARK_API_TEST"; // Special test token
    options.UsePostmark = true;
});
```

With the test token, emails are processed but not actually delivered, allowing safe testing of templates and integration.

## Troubleshooting

### Common Issues

**Issue 1: Emails not sending**
- **Symptoms**: No emails received, no error messages
- **Solution**: Check that `Postmark:Enabled` is `true` and API key is valid

```csharp
// Add logging to verify configuration
public override void ConfigureServices(ServiceConfigurationContext context)
{
    var configuration = context.Services.GetConfiguration();
    var enabled = configuration.GetValue("Postmark:Enabled", false);
    var apiKey = configuration.GetValue("Postmark:ApiKey", string.Empty);
    
    Log.Information("Postmark Configuration - Enabled: {Enabled}, HasApiKey: {HasApiKey}", 
        enabled, !string.IsNullOrWhiteSpace(apiKey));
    
    Configure<AbpPostmarkOptions>(options =>
    {
        options.UsePostmark = enabled;
        options.ApiKey = apiKey;
    });
}
```

**Issue 2: Template not found**
- **Error**: `"The template 'xyz' is not valid or was not found"`
- **Solution**: Verify template ID/alias exists in your Postmark server

**Issue 3: Template variables not rendering**
- **Symptoms**: Emails show `{{variable_name}}` instead of values
- **Solution**: Check template model property names match template variables exactly

```csharp
// Template uses: {{user_name}}
// Model must have: { "user_name", "John Doe" }
// NOT: { "userName", "John Doe" } or { "UserName", "John Doe" }
```

## Best Practices

### Template Management
- **Use template aliases** instead of IDs for better maintainability
- **Version your templates** (e.g., "welcome-email-v2") when making changes
- **Test templates** with sample data before deploying
- **Keep templates in source control** using Postmark's API

### Performance Optimization
- **Use background jobs** for non-critical emails
- **Batch template data preparation** when sending multiple emails
- **Cache company/system information** used across templates
- **Implement email preferences** to reduce unnecessary sends

### Security Considerations
- **Store API keys securely** (Key Vault, environment variables)
- **Validate email addresses** before sending
- **Implement rate limiting** for user-generated emails
- **Use template aliases** to prevent template ID enumeration

## Monitoring and Analytics

Postmark provides detailed analytics out of the box:

- **Delivery rates** and bounce tracking
- **Open and click tracking** for engagement metrics  
- **45-day message retention** for debugging
- **Real-time webhook notifications** for delivery events
- **Spam complaint monitoring**

Access analytics via:
- **Postmark Dashboard** - Visual reports and graphs
- **API endpoints** - Programmatic access to stats
- **Webhook integration** - Real-time event notifications

## Summary

You've successfully learned how to integrate professional email delivery into your ABP applications using Postmark:

- ✅ **Superior deliverability** compared to alternatives like SendGrid
- ✅ **Template-based email system** with dynamic content support
- ✅ **ABP ExtraProperties integration** for clean template data passing
- ✅ **Zero changes** to existing ABP email code required
- ✅ **Professional email templates** with consistent branding
- ✅ **Detailed analytics and monitoring** built-in

The CommunityAbp.Emailing.Postmark module provides a seamless bridge between ABP Framework and Postmark's professional email delivery platform, giving you enterprise-grade email capabilities without the complexity.

## Next Steps

To further enhance your email system:
- Explore [Postmark's webhook system](https://postmarkapp.com/developer/webhooks/webhooks-overview) for delivery tracking
- Implement email preference management for users
- Create automated email sequences using ABP background jobs
- Set up monitoring and alerting for email delivery issues
- Consider implementing A/B testing for email templates

## References

- [Postmark Developer Documentation](https://postmarkapp.com/developer)
- [Official Postmark .NET Client](https://github.com/ActiveCampaign/postmark-dotnet)
- [Postmark Templates API](https://postmarkapp.com/developer/api/templates-api)
- [ABP Framework Email Documentation](https://docs.abp.io/en/abp/latest/Emailing)
- [CommunityAbp.Emailing.Postmark Repository](https://github.com/Clinical-Support-Systems/CommunityAbp.Emailing.Postmark)

## Source Code

The complete CommunityAbp.Emailing.Postmark module source code is available on GitHub:
[https://github.com/Clinical-Support-Systems/CommunityAbp.Emailing.Postmark](https://github.com/Clinical-Support-Systems/CommunityAbp.Emailing.Postmark)

---

## About the Author

**Kori Francis**  
ABP Framework developer with expertise in cloud deployments and .NET Aspire orchestration.

Connect with me:
- 🐦 Twitter: [@kfrancis](https://twitter.com/kfrancis)
- 💼 LinkedIn: [Kori Francis](https://linkedin.com/in/korifrancis)

Community Projects:
- [Password Autorization for Hangfire](https://github.com/Clinical-Support-Systems/CommunityAbp.Hangfire.PasswordAuthorization)
- [Postmark Integration for AspNetZero](https://github.com/kfrancis/CommunityAbp.AspNetZero.Emailing.Postmark)
- [Postmark Integration for ABP](https://github.com/Clinical-Support-Systems/CommunityAbp.Emailing.Postmark)
- [ABP Diagnostics Logging](https://github.com/kfrancis/CommunityAbp.Diagnostics.Logging)
- [WIP General Notifications for ABP](https://github.com/kfrancis/CommunityAbp.UserNotifications)

---

*Found this solution helpful? Share it with your team! Have questions or improvements? Let's discuss in the comments below.*

**Tags**: #ABPFramework #Postmark #Email #TransactionalEmail #Templates #Integration #DotNet